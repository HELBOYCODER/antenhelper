import SwiftUI

struct RootView: View {
    @EnvironmentObject private var monitor: NetworkMonitor
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var notifications: NotificationManager

    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("وضعیت", systemImage: "waveform.path.ecg")
                }
                .tag(0)

            ProfilesView()
                .tabItem {
                    Label("پروفایل‌ها", systemImage: "antenna.radiowaves.left.and.right")
                }
                .tag(1)

            RecoveryView()
                .tabItem {
                    Label("ریکاوری LTE", systemImage: "wrench.and.screwdriver.fill")
                }
                .tag(2)

            HistoryView()
                .tabItem {
                    Label("تاریخچه", systemImage: "clock.arrow.circlepath")
                }
                .tag(3)
        }
        .tint(Theme.accent)
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear {
            wireMonitor()
        }
    }

    private func wireMonitor() {
        monitor.onTransition = { previousSatisfied, currentSatisfied, previousLabel, currentLabel, date in
            if previousSatisfied && !currentSatisfied {
                history.add(
                    .offline,
                    title: "اینترنت قطع شد",
                    detail: "رابط قبلی: \(previousLabel) · وضعیت فعلی: \(currentLabel)",
                    date: date
                )
                notifications.notify(
                    title: "📡 اینترنت قطع شد",
                    body: "آنتن‌یار افت اتصال را دید. برای ریکاوری به تب «ریکاوری LTE» برو."
                )
            } else if !previousSatisfied && currentSatisfied {
                history.add(
                    .recovery,
                    title: "اینترنت برگشت",
                    detail: "رابط جدید: \(currentLabel)",
                    date: date
                )
                notifications.notify(
                    title: "✅ اینترنت برگشت",
                    body: "اتصال دوباره برقرار شد (\(currentLabel))."
                )
            } else if previousLabel != currentLabel {
                let kind: HistoryKind
                if currentLabel.contains("Cellular") {
                    kind = .cellular
                } else if currentLabel.contains("Wi-Fi") {
                    kind = .wifi
                } else {
                    kind = .network
                }
                history.add(
                    kind,
                    title: "تغییر رابط شبکه",
                    detail: "\(previousLabel) ← \(currentLabel)",
                    date: date
                )
            }
        }
    }
}
