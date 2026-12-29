import Foundation
import SwiftUI

struct DiagnosticResult: Identifiable, Equatable {
    enum Category: String {
        case dns
        case domestic
        case international

        var label: String {
            switch self {
            case .dns: return "DNS"
            case .domestic: return "داخلی (ایران)"
            case .international: return "بین‌الملل"
            }
        }
    }

    let id = UUID()
    let category: Category
    let target: String
    let ok: Bool
    let latencyMs: Int
    let detail: String
}

/// نتیجهٔ هوشمند تست هم‌زمان شبکهٔ داخلی ایران و مسیر بین‌الملل
enum NetworkVerdict: Equatable {
    case allHealthy
    case domesticOnly
    case allDown
    case internationalOnly
    case empty

    var title: String {
        switch self {
        case .allHealthy:
            return "آنتن و اینترنت بین‌الملل سالم"
        case .domesticOnly:
            return "آنتن و شبکهٔ ملی وصل است"
        case .allDown:
            return "دیتا/آنتن قطع است"
        case .internationalOnly:
            return "مسیر بین‌الملل سالم است، سایت‌های داخلی جواب ندادند"
        case .empty:
            return "هنوز تستی انجام نشده"
        }
    }

    var message: String {
        switch self {
        case .allHealthy:
            return "هم شبکهٔ داخلی ایران و هم مسیر بین‌الملل جواب می‌دهند. آنتن و دیتا سالم است."
        case .domesticOnly:
            return "مشکل از مسیر بین‌الملل/DNS است (نیازی به دستکاری آنتن نیست)."
        case .allDown:
            return "گام ریکاوری LTE و حالت هواپیما را بزن."
        case .internationalOnly:
            return "آنتن مشکلی ندارد؛ ممکن است محدودیت موقت سایت‌های داخلی باشد. کمی بعد دوباره تست کن."
        case .empty:
            return "دکمهٔ «تست و دیباگ الان» را بزن."
        }
    }

    var icon: String {
        switch self {
        case .allHealthy: return "checkmark.shield.fill"
        case .domesticOnly: return "globe.asia.australia.fill"
        case .allDown: return "exclamationmark.triangle.fill"
        case .internationalOnly: return "globe"
        case .empty: return "questionmark.circle"
        }
    }

    var color: Color {
        switch self {
        case .allHealthy: return .green
        case .domesticOnly: return .orange
        case .allDown: return .red
        case .internationalOnly: return .blue
        case .empty: return .gray
        }
    }
}

struct DiagnosticReport {
    let date: Date
    let results: [DiagnosticResult]

    var dnsResults: [DiagnosticResult] { results.filter { $0.category == .dns } }
    var domesticResults: [DiagnosticResult] { results.filter { $0.category == .domestic } }
    var internationalResults: [DiagnosticResult] { results.filter { $0.category == .international } }

    var domesticPassed: Int { domesticResults.filter { $0.ok }.count }
    var domesticTotal: Int { domesticResults.count }
    var internationalPassed: Int { internationalResults.filter { $0.ok }.count }
    var internationalTotal: Int { internationalResults.count }
    var dnsPassed: Int { dnsResults.filter { $0.ok }.count }
    var dnsTotal: Int { dnsResults.count }

    /// هر تست داخلی که OK باشد کافی است
    var domesticOK: Bool { domesticTotal > 0 && domesticPassed >= 1 }

    /// اکثریت تست‌های بین‌المللی OK باشند (حداقل ۲ از ۳)
    var internationalOK: Bool {
        guard internationalTotal > 0 else { return false }
        let threshold = max(2, (internationalTotal + 1) / 2)
        return internationalPassed >= threshold
    }

    var verdict: NetworkVerdict {
        if domesticTotal == 0 && internationalTotal == 0 { return .empty }
        switch (domesticOK, internationalOK) {
        case (true, true): return .allHealthy
        case (true, false): return .domesticOnly
        case (false, false): return .allDown
        case (false, true): return .internationalOnly
        }
    }

    var summary: String {
        let v = verdict
        return "\(v.title) — داخلی \(domesticPassed)/\(domesticTotal) · بین‌الملل \(internationalPassed)/\(internationalTotal) · DNS \(dnsPassed)/\(dnsTotal) · \(v.message)"
    }
}
