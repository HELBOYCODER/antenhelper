import Foundation
import Network
import CoreTelephony
import Combine

/// مانیتور زندهٔ آنتن/اینترنت: NWPathMonitor + CoreTelephony
final class NetworkMonitor: ObservableObject {
    @Published private(set) var isConnected = false
    @Published private(set) var isKnown = false
    @Published private(set) var activeInterface = "در حال بررسی…"
    @Published private(set) var interfaces: [String] = []
    @Published private(set) var isCellular = false
    @Published private(set) var isWiFi = false
    @Published private(set) var isExpensive = false
    @Published private(set) var isConstrained = false
    @Published private(set) var radioTechnology = "نامشخص"
    @Published private(set) var radioTechnologyRaw = "—"
    @Published private(set) var lastUpdate = Date()

    /// سیم‌کارت‌های شناسایی‌شده از روی MCC/MNC برگشتی CoreTelephony (مثلاً «همراه اول (432-11)»)
    @Published private(set) var simCarriers: [String] = []
    @Published private(set) var matchedCarrierIDs: [String] = []

    /// (وضعیت قبلی متصل؟، وضعیت جدید متصل؟، برچسب قبلی، برچسب جدید، زمان)
    var onTransition: ((_ previousSatisfied: Bool, _ currentSatisfied: Bool, _ previousLabel: String, _ currentLabel: String, _ date: Date) -> Void)?

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "ir.antenhelper.pathmonitor")
    private let telephony = CTTelephonyNetworkInfo()
    private var radioTimer: Timer?
    private var radioObserver: NSObjectProtocol?
    private var lastSatisfied: Bool?
    private var lastInterfaceLabel: String?
    private var started = false

    init() {
        start()
    }

    deinit {
        radioTimer?.invalidate()
        if let radioObserver {
            NotificationCenter.default.removeObserver(radioObserver)
        }
        monitor.cancel()
    }

    func start() {
        guard !started else { return }
        started = true
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.apply(path: path)
            }
        }
        monitor.start(queue: queue)

        radioObserver = NotificationCenter.default.addObserver(
            forName: Notification.Name("kCTRadioAccessTechnologyDidChangeNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refreshCellular()
        }

        radioTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.refreshCellular()
        }
        refreshCellular()
    }

    private func apply(path: NWPath) {
        let satisfied = path.status == .satisfied
        let cellular = path.usesInterfaceType(.cellular)
        let wifi = path.usesInterfaceType(.wifi)
        let wired = path.usesInterfaceType(.wiredEthernet)
        let other = path.usesInterfaceType(.other)

        var names: [String] = []
        if cellular { names.append("Cellular") }
        if wifi { names.append("Wi-Fi") }
        if wired { names.append("Ethernet") }
        if other { names.append("سایر") }

        let label: String
        if !satisfied {
            label = path.status == .requiresConnection ? "در انتظار اتصال" : "بدون اینترنت"
        } else if names.isEmpty {
            label = "متصل"
        } else {
            label = names.joined(separator: " + ")
        }

        let previousSatisfied = lastSatisfied
        let previousLabel = lastInterfaceLabel

        isKnown = true
        isConnected = satisfied
        isCellular = cellular
        isWiFi = wifi
        isExpensive = path.isExpensive
        isConstrained = path.isConstrained
        interfaces = names
        activeInterface = label
        lastUpdate = Date()

        lastSatisfied = satisfied
        lastInterfaceLabel = label

        if let previousSatisfied, let previousLabel {
            if previousSatisfied != satisfied {
                onTransition?(previousSatisfied, satisfied, previousLabel, label, lastUpdate)
            } else if satisfied && previousLabel != label {
                onTransition?(true, true, previousLabel, label, lastUpdate)
            }
        }
    }

    /// خواندن فناوری شبکهٔ رادیویی و اطلاعات سیم‌کارت از CoreTelephony
    func refreshCellular() {
        let map = telephony.serviceCurrentRadioAccessTechnology ?? [:]
        let rawValues = Array(Set(map.values)).sorted()
        if rawValues.isEmpty {
            radioTechnologyRaw = "—"
            radioTechnology = "در دسترس نیست (Wi-Fi یا سیم‌کارت غیرفعال)"
        } else {
            radioTechnologyRaw = rawValues.joined(separator: " / ")
            radioTechnology = rawValues.map(Self.friendlyRadioName).joined(separator: " / ")
        }

        let providers = telephony.serviceSubscriberCellularProviders ?? [:]
        var labels: [String] = []
        var matched: [String] = []
        for (_, carrier) in providers {
            let mcc = carrier.mobileCountryCode ?? ""
            let mnc = carrier.mobileNetworkCode ?? ""
            if mcc.isEmpty && mnc.isEmpty { continue }
            let plmn = "\(mcc)-\(mnc)"
            if let known = CarrierCatalog.carrier(mcc: mcc, mnc: mnc) {
                let text = "\(known.faName) (\(known.plmn))"
                if !labels.contains(text) { labels.append(text) }
                if !matched.contains(known.id) { matched.append(known.id) }
            } else if let name = carrier.carrierName, !name.isEmpty {
                let text = "\(name) (\(plmn))"
                if !labels.contains(text) { labels.append(text) }
            } else {
                let text = "ناشناس (\(plmn))"
                if !labels.contains(text) { labels.append(text) }
            }
        }
        simCarriers = labels.sorted()
        matchedCarrierIDs = matched
    }

    static func friendlyRadioName(_ raw: String) -> String {
        switch raw {
        case "CTRadioAccessTechnologyNR", "CTRadioAccessTechnologyNRNSA":
            return "5G NR"
        case "CTRadioAccessTechnologyLTE":
            return "LTE (4G)"
        case "CTRadioAccessTechnologyWCDMA":
            return "3G WCDMA"
        case "CTRadioAccessTechnologyHSDPA":
            return "3G HSDPA"
        case "CTRadioAccessTechnologyHSUPA":
            return "3G HSUPA"
        case "CTRadioAccessTechnologyCDMAEVDORev0", "CTRadioAccessTechnologyCDMAEVDORevA", "CTRadioAccessTechnologyCDMAEVDORevB":
            return "CDMA EVDO"
        case "CTRadioAccessTechnologyeHRPD":
            return "eHRPD"
        case "CTRadioAccessTechnologyGPRS":
            return "2G GPRS"
        case "CTRadioAccessTechnologyEdge":
            return "2G EDGE"
        case "CTRadioAccessTechnologyCDMA1x":
            return "CDMA 1x"
        default:
            return raw
        }
    }

    var interfaceSummary: String {
        if !isKnown { return "در حال بررسی…" }
        if !isConnected { return "بدون اینترنت" }
        if isCellular && isWiFi { return "Cellular + Wi-Fi" }
        if isCellular { return "دیتای موبایل (Cellular)" }
        if isWiFi { return "Wi-Fi" }
        return activeInterface
    }

    func snapshotLine() -> String {
        var parts: [String] = []
        parts.append("وضعیت: \(interfaceSummary)")
        parts.append("فناوری رادیو: \(radioTechnology)")
        if isExpensive { parts.append("شبکهٔ هزینه‌بر") }
        if isConstrained { parts.append("شبکهٔ محدود (Low Data Mode)") }
        if !simCarriers.isEmpty { parts.append("سیم‌کارت: \(simCarriers.joined(separator: "، "))") }
        return parts.joined(separator: " · ")
    }
}
