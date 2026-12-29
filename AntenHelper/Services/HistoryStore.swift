import Foundation
import Combine

final class HistoryStore: ObservableObject {
    @Published private(set) var events: [HistoryEvent] = []

    private let storageKey = "ir.antenhelper.history.v1"
    private let maxEvents = 400

    init() {
        load()
    }

    func add(_ kind: HistoryKind, title: String, detail: String = "", date: Date = Date()) {
        let event = HistoryEvent(date: date, kind: kind, title: title, detail: detail)
        var updated = events
        updated.insert(event, at: 0)
        if updated.count > maxEvents {
            updated = Array(updated.prefix(maxEvents))
        }
        events = updated
        save()
    }

    func clear() {
        events = []
        save()
    }

    func events(kind: HistoryKind?) -> [HistoryEvent] {
        guard let kind else { return events }
        return events.filter { $0.kind == kind }
    }

    func count(for kind: HistoryKind) -> Int {
        events.filter { $0.kind == kind }.count
    }

    func exportText() -> String {
        let formatter = HistoryFormatter.dateTime
        var lines = ["گزارش تاریخچهٔ آنتن‌یار (AntenHelper)", "تعداد رویدادها: \(events.count)", ""]
        for event in events {
            let detail = event.detail.isEmpty ? "" : " — \(event.detail)"
            lines.append("[\(formatter.string(from: event.date))] [\(event.kind.label)] \(event.title)\(detail)")
        }
        return lines.joined(separator: "\n")
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([HistoryEvent].self, from: data) {
            events = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(events) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}

enum HistoryFormatter {
    static let dateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.calendar = Calendar(identifier: .persian)
        formatter.dateFormat = "yyyy/MM/dd HH:mm:ss"
        return formatter
    }()

    static let timeOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.calendar = Calendar(identifier: .persian)
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()
}
