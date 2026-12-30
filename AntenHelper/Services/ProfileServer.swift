import Foundation
import Network
import Combine
import UIKit

/// سرور محلی HTTP روی 127.0.0.1 با پورت آزاد.
/// پروفایل را در لحظه از `ProfileBuilder` (روی دادهٔ زندهٔ Carriers.json) می‌سازد و با
/// `Content-Type: application/x-apple-aspen-config` به Safari تحویل می‌دهد.
///
/// نکته‌های مهم iOS که در نسخهٔ ۱٫۰٫۱ اصلاح شدند:
/// - هدر `Content-Disposition: attachment` حذف شد؛ Safari با این هدر فایل را «دانلود» می‌کند
///   (در «فایل‌ها» می‌نشیند) و به Settings نمی‌فرستد. برای پیشنهاد نصب پروفایل فقط MIME درست لازم است.
/// - وقتی با `openURL` به Safari می‌رویم، اپ به پس‌زمینه می‌رود و iOS سرور محلی را معلق می‌کند؛
///   از `beginBackgroundTask` استفاده می‌شود تا سرور چند ده ثانیه زنده بماند و Safari پاسخ را بگیرد.
final class ProfileServer: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var port: UInt16?
    @Published private(set) var lastError: String?
    @Published private(set) var requestCount = 0

    private var listener: NWListener?
    private let queue = DispatchQueue(label: "ir.antenhelper.profile-server")
    private var usingLoopbackConstraint = false
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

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
            self.endBackgroundKeepAlive()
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

    // MARK: - زنده نگه داشتن سرور وقتی اپ به پس‌زمینه می‌رود (Safari باز است)

    func beginBackgroundKeepAlive(seconds: TimeInterval = 30) {
        DispatchQueue.main.async {
            self.endBackgroundKeepAlive()
            self.backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "ir.antenhelper.profile-delivery") { [weak self] in
                DispatchQueue.main.async { self?.endBackgroundKeepAlive() }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
                self?.endBackgroundKeepAlive()
            }
        }
    }

    func endBackgroundKeepAlive() {
        guard backgroundTask != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundTask)
        backgroundTask = .invalid
    }

    // MARK: - HTTP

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

        guard let carrier = CarrierCatalog.all.first(where: { $0.fileName == name }) else {
            return httpResponse(
                status: "404 Not Found",
                contentType: "text/plain; charset=utf-8",
                extraHeaders: [],
                body: Data("پروفایل پیدا نشد".utf8)
            )
        }

        // پروفایل در لحظه و فقط از روی دادهٔ زندهٔ Carriers.json ساخته می‌شود
        let body = Self.profileData(for: carrier)

        DispatchQueue.main.async {
            self.requestCount += 1
        }

        // هدر Content-Disposition عمداً فرستاده نمی‌شود (attachment = دانلود ساده در Safari به‌جای پیشنهاد نصب پروفایل)
        return httpResponse(
            status: "200 OK",
            contentType: "application/x-apple-aspen-config",
            extraHeaders: [],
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
        let updated = CarrierCatalog.updatedAtFa
        let html = """
        <!DOCTYPE html>
        <html lang="fa" dir="rtl"><head><meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>آنتن‌یار — سرور محلی پروفایل</title>
        <style>body{font-family:-apple-system,'Vazirmatn',sans-serif;padding:24px;background:#0b1220;color:#f1f5f9}a{color:#34d399}li{margin:12px 0;font-size:18px}</style>
        </head><body>
        <h1>آنتن‌یار — پروفایل‌های ساخته‌شده در لحظه</h1>
        <p>این سرور فقط روی 127.0.0.1 خود گوشی اجراست و به اینترنت نیاز ندارد. دادهٔ اپراتورها: \(updated)</p>
        <ul>\(rows)</ul>
        <p>بعد از زدن «Allow»، به Settings → Profile Downloaded برو و ظرف ۸ دقیقه Install را بزن.</p>
        </body></html>
        """
        return Data(html.utf8)
    }

    /// ساخت پروفایل از روی دادهٔ زندهٔ اپراتور (بدون فایل باندل‌شده)
    static func profileData(for carrier: CarrierProfile) -> Data {
        ProfileBuilder.build(for: carrier)
    }
}
