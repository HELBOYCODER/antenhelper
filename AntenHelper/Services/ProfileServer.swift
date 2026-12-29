import Foundation
import Network
import Combine

/// سرور محلی HTTP روی 127.0.0.1 با پورت آزاد برای تحویل پروفایل‌های .mobileconfig به Safari
final class ProfileServer: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var port: UInt16?
    @Published private(set) var lastError: String?
    @Published private(set) var requestCount = 0

    private var listener: NWListener?
    private let queue = DispatchQueue(label: "ir.antenhelper.profile-server")
    private var usingLoopbackConstraint = false

    var baseURL: URL? {
        guard let port else { return nil }
        return URL(string: "http://127.0.0.1:\(port)/")
    }

    func url(for carrier: CarrierProfile) -> URL? {
        guard let port else { return nil }
        return URL(string: "http://127.0.0.1:\(port)/\(carrier.fileName)")
    }

    func start() {
        guard listener == nil else { return }
        lastError = nil

        let parameters = NWParameters.tcp
        parameters.allowLocalEndpointReuse = true
        parameters.requiredLocalEndpoint = NWEndpoint.hostPort(
            host: NWEndpoint.Host("127.0.0.1"),
            port: NWEndpoint.Port.any
        )
        do {
            let newListener = try NWListener(using: parameters)
            usingLoopbackConstraint = true
            attach(newListener)
        } catch {
            startOnAnyInterface(reason: error.localizedDescription)
        }
    }

    private func startOnAnyInterface(reason: String) {
        let parameters = NWParameters.tcp
        parameters.allowLocalEndpointReuse = true
        do {
            let newListener = try NWListener(using: parameters, on: NWEndpoint.Port.any)
            usingLoopbackConstraint = false
            attach(newListener)
        } catch {
            DispatchQueue.main.async {
                self.lastError = "راه‌اندازی سرور محلی ناموفق بود: \(reason) / \(error.localizedDescription)"
                self.isRunning = false
            }
        }
    }

    private func attach(_ newListener: NWListener) {
        listener = newListener
        newListener.stateUpdateHandler = { [weak self, weak newListener] state in
            guard let self else { return }
            switch state {
            case .ready:
                let resolvedPort = newListener?.port?.rawValue
                if self.usingLoopbackConstraint && (resolvedPort == nil || resolvedPort == 0) {
                    // اگر محدودسازی به loopback با پورت آزاد جواب نداد، روی هر رابطی با پورت آزاد ادامه بده
                    self.listener?.cancel()
                    self.listener = nil
                    self.startOnAnyInterface(reason: "loopback port unavailable")
                    return
                }
                DispatchQueue.main.async {
                    self.port = resolvedPort
                    self.isRunning = resolvedPort != nil
                    self.lastError = resolvedPort == nil ? "پورت آزاد دریافت نشد" : nil
                }
            case .failed(let error):
                let wasLoopback = self.usingLoopbackConstraint
                self.listener?.cancel()
                self.listener = nil
                DispatchQueue.main.async {
                    self.isRunning = false
                    self.port = nil
                    self.lastError = "سرور محلی متوقف شد: \(error.localizedDescription)"
                }
                if wasLoopback {
                    self.startOnAnyInterface(reason: error.localizedDescription)
                }
            case .waiting(let error):
                DispatchQueue.main.async {
                    self.lastError = "در انتظار سرور محلی: \(error.localizedDescription)"
                }
            case .cancelled:
                DispatchQueue.main.async {
                    self.isRunning = false
                    self.port = nil
                }
            default:
                break
            }
        }
        newListener.newConnectionHandler = { [weak self] connection in
            self?.handle(connection)
        }
        newListener.start(queue: queue)
    }

    func stop() {
        listener?.cancel()
        listener = nil
        DispatchQueue.main.async {
            self.isRunning = false
            self.port = nil
        }
    }

    /// انتظار کوتاه تا سرور پورت آزاد را بگیرد (برای دکمهٔ نصب)
    func waitForURL(for carrier: CarrierProfile, timeout: TimeInterval = 2.5) async -> URL? {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if let url = url(for: carrier) { return url }
            try? await Task.sleep(nanoseconds: 80_000_000)
        }
        return url(for: carrier)
    }

    private func handle(_ connection: NWConnection) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 16_384) { [weak self] data, _, _, _ in
            guard let self else {
                connection.cancel()
                return
            }
            let request = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
            let firstLine = request.components(separatedBy: "\r\n").first ?? ""
            let parts = firstLine.split(separator: " ")
            let path = parts.count >= 2 ? String(parts[1]) : "/"
            let response = self.response(for: path)
            connection.send(content: response, completion: .contentProcessed { _ in
                connection.cancel()
            })
        }
    }

    private func response(for path: String) -> Data {
        let cleanPath = path.components(separatedBy: "?").first ?? path
        let name = cleanPath.hasPrefix("/") ? String(cleanPath.dropFirst()) : cleanPath

        if name.isEmpty || name == "index.html" {
            return httpResponse(
                status: "200 OK",
                contentType: "text/html; charset=utf-8",
                extraHeaders: [],
                body: indexHTML()
            )
        }

        guard let carrier = CarrierCatalog.all.first(where: { $0.fileName == name }),
              let body = Self.profileData(for: carrier) else {
            return httpResponse(
                status: "404 Not Found",
                contentType: "text/plain; charset=utf-8",
                extraHeaders: [],
                body: Data("پروفایل پیدا نشد".utf8)
            )
        }

        DispatchQueue.main.async {
            self.requestCount += 1
        }

        return httpResponse(
            status: "200 OK",
            contentType: "application/x-apple-aspen-config",
            extraHeaders: ["Content-Disposition: attachment; filename=\"\(carrier.fileName)\""],
            body: body
        )
    }

    private func httpResponse(status: String, contentType: String, extraHeaders: [String], body: Data) -> Data {
        var header = "HTTP/1.1 \(status)\r\n"
        header += "Content-Type: \(contentType)\r\n"
        header += "Content-Length: \(body.count)\r\n"
        header += "Cache-Control: no-store, no-cache, must-revalidate\r\n"
        header += "Connection: close\r\n"
        for line in extraHeaders {
            header += line + "\r\n"
        }
        header += "\r\n"
        var data = Data(header.utf8)
        data.append(body)
        return data
    }

    private func indexHTML() -> Data {
        var rows = ""
        for carrier in CarrierCatalog.all {
            rows += "<li><a href=\"/\(carrier.fileName)\">\(carrier.faName) — PLMN \(carrier.plmn) — APN \(carrier.apn)</a></li>"
        }
        let html = """
        <!DOCTYPE html>
        <html lang="fa" dir="rtl"><head><meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>آنتن‌یار — سرور محلی پروفایل</title>
        <style>body{font-family:-apple-system,'Vazirmatn',sans-serif;padding:24px;background:#0b1220;color:#f1f5f9}a{color:#34d399}li{margin:12px 0;font-size:18px}</style>
        </head><body>
        <h1>آنتن‌یار — پروفایل‌های آماده</h1>
        <p>این سرور فقط روی 127.0.0.1 خود گوشی اجراست و به اینترنت نیاز ندارد.</p>
        <ul>\(rows)</ul>
        </body></html>
        """
        return Data(html.utf8)
    }

    /// خواندن فایل .mobileconfig از باندل اپ
    static func profileData(for carrier: CarrierProfile) -> Data? {
        guard let url = Bundle.main.url(forResource: carrier.resourceName, withExtension: "mobileconfig") else {
            return nil
        }
        return try? Data(contentsOf: url)
    }

    static func bundledProfileExists(for carrier: CarrierProfile) -> Bool {
        Bundle.main.url(forResource: carrier.resourceName, withExtension: "mobileconfig") != nil
    }
}
