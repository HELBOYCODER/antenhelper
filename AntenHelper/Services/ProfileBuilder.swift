import Foundation

/// پروفایل‌ساز اختصاصی آنتن‌یار.
/// پروفایل `.mobileconfig` را در لحظه و فقط از روی دادهٔ زندهٔ `Carriers.json` می‌سازد؛
/// هیچ فایل آماده یا کپی‌شده‌ای از ریپوی دیگری در اپ وجود ندارد.
///
/// کلیدهای APN دقیقاً همان کلیدهای مستندشدهٔ اپل در پیلود رسمی `com.apple.cellular` هستند:
/// `Name`, `AuthenticationType`, `Username`, `Password`, `ProxyServer`, `ProxyPort`,
/// `AllowedProtocolMask`, `AllowedProtocolMaskInRoaming`, `AllowedProtocolMaskInDomesticRoaming`,
/// `EnableXLAT464` و برای `AttachAPN`: `Name`, `AuthenticationType`, `Username`, `Password`,
/// `AllowedProtocolMask`.
enum ProfileBuilder {
    static let organization = "AntenHelper"
    static let displayNamePrefix = "آنتن‌یار"
    static let profileIdentifierPrefix = "ir.antenhelper.profile."
    static let cellularIdentifierPrefix = "ir.antenhelper.cellular."
    static let profileVersion = 1

    // MARK: - شناسه‌ها و متن‌ها

    static func profileIdentifier(for carrier: CarrierProfile) -> String {
        profileIdentifierPrefix + carrier.profileUUID.uppercased()
    }

    static func cellularIdentifier(for carrier: CarrierProfile) -> String {
        cellularIdentifierPrefix + carrier.cellularUUID.uppercased()
    }

    static func displayName(for carrier: CarrierProfile) -> String {
        "\(displayNamePrefix) — \(carrier.faName)"
    }

    static func consentText(for carrier: CarrierProfile) -> String {
        "این پروفایل را آنتن‌یار (AntenHelper) روی همین گوشی می‌سازد و تنظیمات شبکهٔ سلولی (APN) اپراتور \(carrier.faName) با PLMN \(carrier.plmn) را برای سیم‌کارت دادهٔ انتخاب‌شده اعمال می‌کند. با حذف پروفایل، همین تنظیمات هم حذف می‌شود. فقط روی گوشی خودت نصبش کن."
    }

    static func payloadDescription(for carrier: CarrierProfile) -> String {
        "APN: \(carrier.apn) · \(carrier.protocolLabel) · احراز هویت \(carrier.auth) — ساخته‌شده در لحظه توسط آنتن‌یار · دادهٔ \(carrier.updatedAt)"
    }

    static func profileDescription(for carrier: CarrierProfile) -> String {
        "پروفایل دادهٔ سلولی \(carrier.faName) (\(carrier.enName)) — APN \(carrier.apn) — PLMN \(carrier.plmn) — سازنده: آنتن‌یار — بدون هیچ VPN یا پروکسی."
    }

    // MARK: - ساخت XML plist

    /// خروجی پروفایل به‌صورت XML plist (استفاده در سرور محلی و ذخیره در فایل‌ها)
    static func xml(for carrier: CarrierProfile) -> String {
        var out = ""
        out += "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        out += "<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n"
        out += "<plist version=\"1.0\">\n"
        out += line(0, "<dict>")

        // ConsentText
        out += line(1, "<key>ConsentText</key>")
        out += line(1, "<dict>")
        out += line(2, "<key>default</key>")
        out += line(2, "<string>\(escape(consentText(for: carrier)))</string>")
        out += line(1, "</dict>")

        // PayloadContent → com.apple.cellular
        out += line(1, "<key>PayloadContent</key>")
        out += line(1, "<array>")
        out += line(2, "<dict>")

        // APNs
        out += line(3, "<key>APNs</key>")
        out += line(3, "<array>")
        out += line(4, "<dict>")
        out += keyInt(5, "AllowedProtocolMask", carrier.allowedProtocolMask)
        out += keyInt(5, "AllowedProtocolMaskInDomesticRoaming", carrier.allowedProtocolMask)
        out += keyInt(5, "AllowedProtocolMaskInRoaming", carrier.allowedProtocolMask)
        out += keyString(5, "AuthenticationType", carrier.auth)
        out += line(5, "<key>EnableXLAT464</key>")
        out += line(5, "<false/>")
        out += keyString(5, "Name", carrier.apn)
        if let username = carrier.username, !username.isEmpty {
            out += keyString(5, "Username", username)
        }
        if let password = carrier.password, !password.isEmpty {
            out += keyString(5, "Password", password)
        }
        out += line(4, "</dict>")
        out += line(3, "</array>")

        // AttachAPN (اختیاری)
        if let attach = carrier.attachAPN, !attach.isEmpty {
            out += line(3, "<key>AttachAPN</key>")
            out += line(3, "<dict>")
            out += keyInt(4, "AllowedProtocolMask", carrier.allowedProtocolMask)
            out += keyString(4, "AuthenticationType", carrier.attachAuth ?? carrier.auth)
            out += keyString(4, "Name", attach)
            if let username = carrier.username, !username.isEmpty {
                out += keyString(4, "Username", username)
            }
            if let password = carrier.password, !password.isEmpty {
                out += keyString(4, "Password", password)
            }
            out += line(3, "</dict>")
        }

        out += keyString(3, "PayloadDescription", payloadDescription(for: carrier))
        out += keyString(3, "PayloadDisplayName", displayName(for: carrier) + " (Cellular)")
        out += keyString(3, "PayloadIdentifier", cellularIdentifier(for: carrier))
        out += keyString(3, "PayloadType", "com.apple.cellular")
        out += keyString(3, "PayloadUUID", carrier.cellularUUID.uppercased())
        out += keyInt(3, "PayloadVersion", profileVersion)

        out += line(2, "</dict>")
        out += line(1, "</array>")

        // کلیدهای سطح بالای پروفایل
        out += keyString(1, "PayloadDescription", profileDescription(for: carrier))
        out += keyString(1, "PayloadDisplayName", displayName(for: carrier))
        out += keyString(1, "PayloadIdentifier", profileIdentifier(for: carrier))
        out += keyString(1, "PayloadOrganization", organization)
        out += line(1, "<key>PayloadRemovalDisallowed</key>")
        out += line(1, "<false/>")
        out += keyString(1, "PayloadType", "Configuration")
        out += keyString(1, "PayloadUUID", carrier.profileUUID.uppercased())
        out += keyInt(1, "PayloadVersion", profileVersion)

        out += line(0, "</dict>")
        out += "</plist>\n"
        return out
    }

    /// خروجی پروفایل برای تحویل به Safari یا ذخیره روی دیسک
    static func build(for carrier: CarrierProfile) -> Data {
        Data(xml(for: carrier).utf8)
    }

    // MARK: - ذخیره در Documents (مسیر جایگزین: فایل‌ها / Share Sheet)

    /// پروفایل را در Documents/Profiles می‌نویسد تا از «فایل‌ها» یا Share Sheet قابل باز کردن باشد.
    static func exportFile(for carrier: CarrierProfile) -> URL? {
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let folder = docs.appendingPathComponent("Profiles", isDirectory: true)
        do {
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            let url = folder.appendingPathComponent(carrier.fileName)
            try build(for: carrier).write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    // MARK: - ابزارها

    private static func line(_ indent: Int, _ text: String) -> String {
        String(repeating: "\t", count: indent) + text + "\n"
    }

    private static func keyString(_ indent: Int, _ key: String, _ value: String) -> String {
        line(indent, "<key>\(escape(key))</key>") + line(indent, "<string>\(escape(value))</string>")
    }

    private static func keyInt(_ indent: Int, _ key: String, _ value: Int) -> String {
        line(indent, "<key>\(escape(key))</key>") + line(indent, "<integer>\(value)</integer>")
    }

    static func escape(_ value: String) -> String {
        var out = value
        out = out.replacingOccurrences(of: "&", with: "&amp;")
        out = out.replacingOccurrences(of: "<", with: "&lt;")
        out = out.replacingOccurrences(of: ">", with: "&gt;")
        out = out.replacingOccurrences(of: "\"", with: "&quot;")
        out = out.replacingOccurrences(of: "'", with: "&apos;")
        return out
    }
}
