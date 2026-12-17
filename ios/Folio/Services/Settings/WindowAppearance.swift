import SwiftUI
import UIKit

/// Applies the Theme setting to every window of the app, sheets included (SPEC §3.2).
/// `preferredColorScheme(nil)` doesn't hand control back to the system after a forced
/// light/dark until a trait change (the app switcher), so the override goes on the windows.
@MainActor
enum WindowAppearance {
    static func apply(_ preference: AppearancePreference) {
        let style: UIUserInterfaceStyle = switch preference {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows where window.overrideUserInterfaceStyle != style {
                window.overrideUserInterfaceStyle = style
            }
        }
    }

    /// The theme colour on every window, for the UIKit-drawn controls (menu pickers, alerts)
    /// that read the window's tint rather than SwiftUI's (December 2026).
    static func applyTint() {
        let tint = UIColor(Color.accentText)
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.tintColor = tint }
        }
    }
}
