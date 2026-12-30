import SwiftUI
import Foundation

/// یک منبع داده‌ای برای رکورد اپراتور (سایت اپراتور، ویکی‌پدیا، گزارش‌ها).
struct CarrierSource: Decodable, Hashable {
    let title: String
    let url: String

    var link: URL? { URL(string: url) }
}

/// یک اپراتور ایرانی به‌همراه دادهٔ زنده‌اش.
/// همهٔ مقادیر از `Resources/Carriers.json` بارگذاری می‌شوند و پروفایل `.mobileconfig`
/// در لحظه توسط `ProfileBuilder` از روی همین داده ساخته می‌شود (هیچ فایل آماده‌ای در اپ نیست).
struct CarrierProfile: Identifiable, Hashable, Decodable {
    let id: String
    let faName: String
    let enName: String
    let operatorName: String?
    let kind: String?              // MNO / MVNO
    let hostedOn: String?

    // شبکه (MCC 432)
    let mcc: String
    let mnc: String
    let networkCode: String?

    // تنظیمات APN
    let apn: String
    let apnAlias: String?
    let username: String?
    let password: String?
    let auth: String
    let allowedProtocolMask: Int
    let protocolNote: String?
    let attachAPN: String?
    let attachAuth: String?

    // IMS / VoLTE / باندها
    let imsAPN: String?
    let volte: String?
    let bands: String?
    let technologies: String?

    // نمایش
    let icon: String
    let accentHex: String
    let extra: String?

    // شناسه‌های ثابت و اختصاصی آنتن‌یار برای این اپراتور
    let profileUUID: String
    let cellularUUID: String
    let updatedAt: String
    let sources: [CarrierSource]?

    var accent: Color { Color(hex: accentHex) }
    /// نام قدیمیِ فیلد برای سازگاری با DashboardView
    var ims: String? { imsAPN }
    var hasAttachAPN: Bool { attachAPN != nil }
    var plmn: String { "\(mcc)-\(mnc)" }
    var mncNumber: Int { Int(mnc) ?? -1 }
    var shortUUID: String { String(profileUUID.prefix(8)) }
    var fileName: String { "antenhelper-\(id).mobileconfig" }

    var apnDisplay: String {
        if let apnAlias, !apnAlias.isEmpty { return "\(apn) · \(apnAlias)" }
        return apn
    }

    var protocolLabel: String {
        switch allowedProtocolMask {
        case 1: return "IPv4"
        case 2: return "IPv6"
        default: return "IPv4 + IPv6"
        }
    }

    var sourceList: [CarrierSource] { sources ?? [] }
}

/// اپراتورهای دیگر با MCC 432 که دادهٔ کافی برای ساخت پروفایل ندارند (برای شفافیت در جدول می‌آیند).
struct NetworkRecord: Identifiable, Hashable, Decodable {
    let id: String
    let faName: String
    let enName: String
    let mcc: String
    let mnc: String
    let kind: String?
    let hostedOn: String?
    let note: String?
    let sources: [CarrierSource]?

    var plmn: String { "\(mcc)-\(mnc)" }
    var sourceList: [CarrierSource] { sources ?? [] }
}

/// ساختار فایل `Carriers.json`
struct CarrierDatabaseFile: Decodable {
    let schemaVersion: Int
    let generatedAt: String
    let updatedAtFa: String
    let region: String?
    let note: String?
    let carriers: [CarrierProfile]
    let otherNetworks: [NetworkRecord]?
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }

    /// مثال: "159A6A"
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(hex: UInt32(value & 0xFFFFFF))
    }
}

enum CarrierCatalog {
    /// فایل دادهٔ زندهٔ اپراتورها (از باندل اپ خوانده می‌شود)
    static let database: CarrierDatabaseFile? = loadDatabase()

    static let all: [CarrierProfile] = database?.carriers ?? []
    static let otherNetworks: [NetworkRecord] = database?.otherNetworks ?? []

    static var isLoaded: Bool { !all.isEmpty }

    static var updatedAtFa: String {
        database?.updatedAtFa ?? "—"
    }

    static var generatedAt: String {
        database?.generatedAt ?? "—"
    }

    static var region: String {
        database?.region ?? "ایران — MCC 432"
    }

    /// همهٔ منابع یکتا (برای نمایش در بخش «منبع داده‌ها»)
    static var allSources: [CarrierSource] {
        var seen = Set<String>()
        var result: [CarrierSource] = []
        for carrier in all {
            for source in carrier.sourceList where !seen.contains(source.url) {
                seen.insert(source.url)
                result.append(source)
            }
        }
        return result
    }

    static func carrier(withID id: String) -> CarrierProfile? {
        all.first { $0.id == id }
    }

    static func carrier(forPLMN plmn: String) -> CarrierProfile? {
        all.first { $0.plmn == plmn }
    }

    /// تطبیق با MCC/MNC برگشتی از CoreTelephony (مثلاً MNC «08» یا «8» هر دو یکی‌اند)
    static func carrier(mcc: String, mnc: String) -> CarrierProfile? {
        guard mcc.isEmpty || mcc == "432" else { return nil }
        guard let value = Int(mnc) else { return nil }
        return all.first { $0.mncNumber == value }
    }

    private static func loadDatabase() -> CarrierDatabaseFile? {
        let url = Bundle.main.url(forResource: "Carriers", withExtension: "json")
            ?? Bundle.main.url(forResource: "Carriers", withExtension: "json", subdirectory: "Resources")
        guard let url,
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(CarrierDatabaseFile.self, from: data) else {
            return nil
        }
        return file
    }
}
