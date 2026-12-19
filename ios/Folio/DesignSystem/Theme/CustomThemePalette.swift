import SwiftUI
import UIKit

/// Turns any colour from the colour wheel into a theme (December 2026): the colour itself for
/// marks, then a darker or lighter form wherever text has to stay readable (WCAG AA, 4.5:1) —
/// white on `strong`, and `text` on the page in light and dark.
///
/// `nonisolated`: iOS resolves the dynamic colours below on background threads while drawing,
/// and a provider written in main-actor code traps there (the build 168 crash, DECISIONS 342).
nonisolated enum CustomThemePalette {
    struct RGB: Equatable {
        var red: Double
        var green: Double
        var blue: Double

        init(red: Double, green: Double, blue: Double) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        init(_ color: Color) {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
                .getRed(&r, green: &g, blue: &b, alpha: &a)
            self.init(red: min(max(r, 0), 1), green: min(max(g, 0), 1), blue: min(max(b, 0), 1))
        }

        init?(hex: String) {
            guard hex.count == 6, let value = Int(hex, radix: 16) else { return nil }
            self.init(red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255,
                      blue: Double(value & 0xFF) / 255)
        }

        var hex: String {
            String(format: "%02X%02X%02X", Int(red * 255), Int(green * 255), Int(blue * 255))
        }

        var color: Color { Color(uiColor) }
        var uiColor: UIColor { UIColor(red: red, green: green, blue: blue, alpha: 1) }

        /// WCAG relative luminance.
        var luminance: Double {
            func channel(_ c: Double) -> Double { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
            return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
        }

        func contrast(with other: RGB) -> Double {
            let (a, b) = (luminance, other.luminance)
            return (max(a, b) + 0.05) / (min(a, b) + 0.05)
        }

        /// Mixed toward black (`amount` < 0) or white (`amount` > 0).
        func mixed(_ amount: Double) -> RGB {
            let target = amount < 0 ? 0.0 : 1.0
            let t = abs(amount)
            return RGB(red: red + (target - red) * t, green: green + (target - green) * t, blue: blue + (target - blue) * t)
        }
    }

    /// The pages text sits on, from the `bg` token (light, dark).
    static let lightPage = RGB(red: 0.969, green: 0.965, blue: 0.984)
    static let darkPage = RGB(red: 0.07, green: 0.07, blue: 0.11)
    static let white = RGB(red: 1, green: 1, blue: 1)

    static func palette(for rgb: RGB) -> ThemePalette {
        let darkAccent = rgb.luminance < 0.18 ? readable(rgb, on: darkPage, towardWhite: true, minimum: 3) : rgb
        let strong = readable(rgb, on: white, towardWhite: false, minimum: 4.5)
        let lightText = readable(rgb, on: lightPage, towardWhite: false, minimum: 4.5)
        let darkText = readable(rgb, on: darkPage, towardWhite: true, minimum: 4.5)
        return ThemePalette(accent: dynamic(light: rgb, dark: darkAccent),
                            strong: dynamic(light: strong, dark: strong),
                            text: dynamic(light: lightText, dark: darkText))
    }

    /// The colour, mixed toward black or white in small steps until it reaches `minimum` contrast.
    static func readable(_ rgb: RGB, on page: RGB, towardWhite: Bool, minimum: Double) -> RGB {
        var step = 0.0
        var candidate = rgb
        while candidate.contrast(with: page) < minimum, step < 1 {
            step += 0.05
            candidate = rgb.mixed(towardWhite ? step : -step)
        }
        return candidate
    }

    private static func dynamic(light: RGB, dark: RGB) -> Color {
        let (lightColor, darkColor) = (light.uiColor, dark.uiColor)
        return Color(UIColor { $0.userInterfaceStyle == .dark ? darkColor : lightColor })
    }
}
