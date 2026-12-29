import Foundation
import Network

/// تست زندهٔ اتصال با تفکیک «شبکهٔ داخلی ایران» از «مسیر بین‌الملل»
enum NetworkDiagnostics {
    private struct HTTPSTarget {
        let name: String
        let url: URL
        let category: DiagnosticResult.Category
        let accepted: ClosedRange<Int>
        let expectedBodyToken: String?
    }

    private static let dnsHosts: [String] = [
        "captive.apple.com",
        "www.google.com",
        "www.digikala.com"
    ]

    private static let httpsTargets: [HTTPSTarget] = [
        // مسیر بین‌الملل
        HTTPSTarget(
            name: "captive.apple.com",
            url: URL(string: "https://captive.apple.com/hotspot-detect.html")!,
            category: .international,
            accepted: 200...200,
            expectedBodyToken: "Success"
        ),
        HTTPSTarget(
            name: "google.com/generate_204",
            url: URL(string: "https://www.google.com/generate_204")!,
            category: .international,
            accepted: 200...204,
            expectedBodyToken: nil
        ),
        HTTPSTarget(
            name: "1.1.1.1 (Cloudflare)",
            url: URL(string: "https://1.1.1.1/cdn-cgi/trace")!,
            category: .international,
            accepted: 200...200,
            expectedBodyToken: nil
        ),
        // شبکهٔ داخلی ایران
        HTTPSTarget(
            name: "digikala.com",
            url: URL(string: "https://www.digikala.com/")!,
            category: .domestic,
            accepted: 200...399,
            expectedBodyToken: nil
        ),
        HTTPSTarget(
            name: "aparat.com",
            url: URL(string: "https://www.aparat.com/")!,
            category: .domestic,
            accepted: 200...399,
            expectedBodyToken: nil
        )
    ]

    static func runAll() async -> DiagnosticReport {
        var collected: [DiagnosticResult] = []

        await withTaskGroup(of: DiagnosticResult.self) { group in
            for host in dnsHosts {
                group.addTask {
                    await dnsLookup(host)
                }
            }
            for target in httpsTargets {
                group.addTask {
                    await httpsCheck(target)
                }
            }
            for await result in group {
                collected.append(result)
            }
        }

        let dnsOrder = dnsHosts
        let httpsOrder = httpsTargets
        let sorted = collected.sorted { lhs, rhs in
            orderIndex(lhs, dnsOrder: dnsOrder, httpsOrder: httpsOrder) <
            orderIndex(rhs, dnsOrder: dnsOrder, httpsOrder: httpsOrder)
        }
        return DiagnosticReport(date: Date(), results: sorted)
    }

    private static func orderIndex(_ result: DiagnosticResult,
                                   dnsOrder: [String],
                                   httpsOrder: [HTTPSTarget]) -> Int {
        switch result.category {
        case .dns:
            return dnsOrder.firstIndex(of: result.target) ?? 100
        case .international, .domestic:
            let index = httpsOrder.firstIndex { $0.name == result.target && $0.category == result.category } ?? 100
            return 10 + index
        }
    }

    private static func dnsLookup(_ host: String) async -> DiagnosticResult {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                var hints = addrinfo()
                hints.ai_family = AF_UNSPEC
                hints.ai_socktype = SOCK_STREAM
                hints.ai_protocol = IPPROTO_TCP
                var info: UnsafeMutablePointer<addrinfo>?
                let start = Date()
                let status = getaddrinfo(host, nil, &hints, &info)
                let latency = max(0, Int(Date().timeIntervalSince(start) * 1000))
                defer { if let info { freeaddrinfo(info) } }

                if status == 0, let info {
                    var addresses: [String] = []
                    var cursor: UnsafeMutablePointer<addrinfo>? = info
                    while let current = cursor {
                        var buffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                        let converted = getnameinfo(
                            current.pointee.ai_addr,
                            current.pointee.ai_addrlen,
                            &buffer,
                            socklen_t(buffer.count),
                            nil,
                            0,
                            NI_NUMERICHOST
                        )
                        if converted == 0 {
                            let ip = String(cString: buffer)
                            if !addresses.contains(ip) { addresses.append(ip) }
                        }
                        cursor = current.pointee.ai_next
                    }
                    let shown = addresses.prefix(3).joined(separator: ", ")
                    let detail = addresses.isEmpty ? "پاسخ DNS دریافت شد" : "آدرس: \(shown)"
                    continuation.resume(returning: DiagnosticResult(
                        category: .dns,
                        target: host,
                        ok: true,
                        latencyMs: latency,
                        detail: detail
                    ))
                } else {
                    let message = String(cString: gai_strerror(status))
                    continuation.resume(returning: DiagnosticResult(
                        category: .dns,
                        target: host,
                        ok: false,
                        latencyMs: latency,
                        detail: "خطای DNS: \(message)"
                    ))
                }
            }
        }
    }

    private static func httpsCheck(_ target: HTTPSTarget) async -> DiagnosticResult {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 6
        configuration.timeoutIntervalForResource = 8
        configuration.waitsForConnectivity = false
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        let session = URLSession(configuration: configuration)
        defer { session.finishTasksAndInvalidate() }

        var request = URLRequest(url: target.url)
        request.httpMethod = "GET"
        request.timeoutInterval = 6
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.setValue("AntenHelper/1.0 (iOS network diagnostics)", forHTTPHeaderField: "User-Agent")

        let start = Date()
        do {
            let (data, response) = try await session.data(for: request)
            let latency = max(0, Int(Date().timeIntervalSince(start) * 1000))
            guard let http = response as? HTTPURLResponse else {
                return DiagnosticResult(
                    category: target.category,
                    target: target.name,
                    ok: false,
                    latencyMs: latency,
                    detail: "پاسخ HTTP دریافت نشد"
                )
            }
            var ok = target.accepted.contains(http.statusCode)
            var detail = "کد \(http.statusCode) · \(data.count) بایت"
            if let token = target.expectedBodyToken {
                let text = String(data: data, encoding: .utf8) ?? ""
                let hasToken = text.contains(token)
                if ok && !hasToken {
                    ok = false
                    detail += " · متن مورد انتظار («\(token)») دیده نشد"
                } else if hasToken {
                    detail += " · پاسخ «\(token)»"
                }
            }
            return DiagnosticResult(
                category: target.category,
                target: target.name,
                ok: ok,
                latencyMs: latency,
                detail: detail
            )
        } catch {
            let latency = max(0, Int(Date().timeIntervalSince(start) * 1000))
            return DiagnosticResult(
                category: target.category,
                target: target.name,
                ok: false,
                latencyMs: latency,
                detail: "خطا: \(error.localizedDescription)"
            )
        }
    }
}
