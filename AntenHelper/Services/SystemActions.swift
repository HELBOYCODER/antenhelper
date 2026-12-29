import UIKit

/// باز کردن صفحات سیستمی با URLهای رسمی iOS
enum SystemActions {
    /// باز کردن صفحهٔ تنظیمات همین اپ (UIApplication.openSettingsURLString)
    static func openAppSettings() {
        Task { @MainActor in
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(url)
        }
    }

    /// باز کردن اپ Shortcuts
    static func openShortcuts() {
        Task { @MainActor in
            guard let url = URL(string: "shortcuts://") else { return }
            UIApplication.shared.open(url)
        }
    }

    /// باز کردن یک آدرس وب در Safari
    static func open(_ url: URL) {
        Task { @MainActor in
            UIApplication.shared.open(url)
        }
    }
}
