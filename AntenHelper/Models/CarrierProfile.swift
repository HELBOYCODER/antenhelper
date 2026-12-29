import SwiftUI

/// یک اپراتور ایرانی به‌همراه پروفایل تمیز .mobileconfig داخلی اپ.
/// داده‌های شبکه (MCC/MNC/PLMN/VoLTE/Band) بر پایهٔ جدول زندهٔ اپراتورهای ایران (MCC 432) — آذر/دی ۱۴۰۵.
struct CarrierProfile: Identifiable, Hashable {
    let id: String
    let faName: String
    let enName: String
    let apn: String
    let apnAlias: String?
    let auth: String
    let protocolLabel: String
    let attachAPN: String?
    let fileName: String
    let resourceName: String
    let profileUUID: String
    let icon: String
    let accentHex: UInt32

    // جدول زندهٔ اپراتورهای ایران (MCC 432)
    let mcc: String
    let mnc: String
    let networkCode: String?
    let bands: String?
    let volte: String?
    let ims: String?
    let extra: String?

    var accent: Color { Color(hex: accentHex) }
    var hasAttachAPN: Bool { attachAPN != nil }
    var plmn: String { "\(mcc)-\(mnc)" }
    var mncNumber: Int { Int(mnc) ?? -1 }
    var apnDisplay: String {
        if let apnAlias { return "\(apn) · \(apnAlias)" }
        return apn
    }
    var shortUUID: String { String(profileUUID.prefix(8)) }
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
}

enum CarrierCatalog {
    /// تمام ۶ پروفایل تمیز از مخزن AmyraxVPN-Main/anten (iRegister 1.1)
    /// فایل‌های .mobileconfig عیناً همان فایل‌های منتشرشده هستند و تغییر نکرده‌اند.
    static let all: [CarrierProfile] = [
        CarrierProfile(
            id: "mci",
            faName: "همراه اول",
            enName: "MCI · Hamrah Aval",
            apn: "mcinet",
            apnAlias: nil,
            auth: "PAP",
            protocolLabel: "IPv4 + IPv6",
            attachAPN: nil,
            fileName: "anten-mci.mobileconfig",
            resourceName: "anten-mci",
            profileUUID: "4B59EA92-FAC5-4C8C-98DD-1B6E4A5EA61B",
            icon: "antenna.radiowaves.left.and.right",
            accentHex: 0x159A6A,
            mcc: "432",
            mnc: "11",
            networkCode: "IRN11",
            bands: nil,
            volte: nil,
            ims: nil,
            extra: "دوپروتکله IPv4/IPv6، بدون AttachAPN، احراز هویت PAP"
        ),
        CarrierProfile(
            id: "irancell",
            faName: "ایرانسل",
            enName: "MTN Irancell",
            apn: "mtnirancell",
            apnAlias: nil,
            auth: "PAP",
            protocolLabel: "IPv4",
            attachAPN: "mtnirancell",
            fileName: "anten-irancell.mobileconfig",
            resourceName: "anten-irancell",
            profileUUID: "6591CE53-EAB8-4D5F-9187-9F8E3B07E66C",
            icon: "antenna.radiowaves.left.and.right",
            accentHex: 0xE0A100,
            mcc: "432",
            mnc: "35",
            networkCode: "IRNMI",
            bands: "LTE 1800 / 2600 / 3500",
            volte: "تأییدشده (Dec 2026)",
            ims: nil,
            extra: "IPv4 همراه AttachAPN، احراز هویت PAP"
        ),
        CarrierProfile(
            id: "rightel",
            faName: "رایتل",
            enName: "Rightel",
            apn: "rightel",
            apnAlias: "RighTel",
            auth: "PAP",
            protocolLabel: "IPv4 + IPv6",
            attachAPN: nil,
            fileName: "anten-rightel.mobileconfig",
            resourceName: "anten-rightel",
            profileUUID: "38EB3FBA-2851-4FB0-8DDC-0470FC5860B0",
            icon: "antenna.radiowaves.left.and.right",
            accentHex: 0x7C4DFF,
            mcc: "432",
            mnc: "20",
            networkCode: "IRNTT",
            bands: nil,
            volte: nil,
            ims: nil,
            extra: "APN رسمی RighTel (در پروفایل: rightel)"
        ),
        CarrierProfile(
            id: "shatel",
            faName: "شاتل موبایل",
            enName: "Shatel Mobile · 0998",
            apn: "shatelmobile",
            apnAlias: nil,
            auth: "PAP",
            protocolLabel: "IPv4 + IPv6",
            attachAPN: nil,
            fileName: "anten-shatel.mobileconfig",
            resourceName: "anten-shatel",
            profileUUID: "C66F2AD3-43FE-497E-8797-0816EB5AA825",
            icon: "antenna.radiowaves.left.and.right",
            accentHex: 0x0097A7,
            mcc: "432",
            mnc: "08",
            networkCode: nil,
            bands: nil,
            volte: nil,
            ims: "SHM-IMS",
            extra: "APN و Username: shatelmobile"
        ),
        CarrierProfile(
            id: "samantel",
            faName: "سامانتل",
            enName: "Samantel",
            apn: "samantel",
            apnAlias: nil,
            auth: "PAP",
            protocolLabel: "IPv4 + IPv6",
            attachAPN: nil,
            fileName: "anten-samantel.mobileconfig",
            resourceName: "anten-samantel",
            profileUUID: "E7B68EF6-2FDA-46BC-B384-D05DB9D79428",
            icon: "antenna.radiowaves.left.and.right",
            accentHex: 0x3F51B5,
            mcc: "432",
            mnc: "10",
            networkCode: nil,
            bands: nil,
            volte: nil,
            ims: nil,
            extra: nil
        ),
        CarrierProfile(
            id: "aptel",
            faName: "آپتل",
            enName: "ApTel",
            apn: "aptel",
            apnAlias: nil,
            auth: "PAP",
            protocolLabel: "IPv4 + IPv6",
            attachAPN: nil,
            fileName: "anten-aptel.mobileconfig",
            resourceName: "anten-aptel",
            profileUUID: "EE5F1F2F-ADCB-4CC2-BE40-B7E5272C2FFA",
            icon: "antenna.radiowaves.left.and.right",
            accentHex: 0xEF6C00,
            mcc: "432",
            mnc: "02",
            networkCode: nil,
            bands: nil,
            volte: nil,
            ims: nil,
            extra: nil
        )
    ]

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
}
