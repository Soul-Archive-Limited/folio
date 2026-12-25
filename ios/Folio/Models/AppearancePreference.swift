import SwiftUI

/// Theme setting (SPEC §3.2): follow the system, or force light or dark.
nonisolated enum AppearancePreference: String, CaseIterable, Sendable {
    case system, light, dark

    var name: String {
        switch self {
        case .system: String(localized: "System")
        case .light: String(localized: "Light")
        case .dark: String(localized: "Dark")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
