import SwiftUI

enum HistoryKind: String, Codable, CaseIterable, Identifiable {
    case network, wifi, cellular, offline, recovery, diagnostic, profile, info

    var id: String { rawValue }

    var label: String {
        switch self {
        case .network: return "شبکه"
        case .wifi: return "Wi-Fi"
        case .cellular: return "دیتای موبایل"
        case .offline: return "قطعی"
        case .recovery: return "بازیابی"
        case .diagnostic: return "دیباگ"
        case .profile: return "پروفایل"
        case .info: return "عمومی"
        }
    }

    var icon: String {
        switch self {
        case .network: return "arrow.triangle.2.circlepath"
        case .wifi: return "wifi"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .offline: return "wifi.slash"
        case .recovery: return "checkmark.circle.fill"
        case .diagnostic: return "stethoscope"
        case .profile: return "doc.badge.plus"
        case .info: return "info.circle"
        }
    }

    var color: Color {
        switch self {
        case .network: return .blue
        case .wifi: return .cyan
        case .cellular: return .green
        case .offline: return .red
        case .recovery: return .mint
        case .diagnostic: return .purple
        case .profile: return .orange
        case .info: return .gray
        }
    }
}

struct HistoryEvent: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var kind: HistoryKind
    var title: String
    var detail: String
}
