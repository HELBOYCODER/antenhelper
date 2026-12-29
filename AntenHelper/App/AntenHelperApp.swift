import SwiftUI

@main
struct AntenHelperApp: App {
    @StateObject private var monitor = NetworkMonitor()
    @StateObject private var history = HistoryStore()
    @StateObject private var server = ProfileServer()
    @StateObject private var notifications = NotificationManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(monitor)
                .environmentObject(history)
                .environmentObject(server)
                .environmentObject(notifications)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "fa_IR"))
        }
    }
}
