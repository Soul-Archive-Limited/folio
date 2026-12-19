import SwiftUI

/// The theme colours in Profile → Appearance (owner request, December 2026): Ink, Folio's own,
/// and eight more, each an accent with its "strong" (under white text) and "text" (words) forms
/// from the shared tokens. `custom` is any colour from the colour wheel (`CustomThemePalette`).
enum ThemeColor: String, CaseIterable, Identifiable {
    case ink, rose, coral, amber, sage, teal, ocean, plum, graphite, custom

    var id: String { rawValue }

    /// The ready-made colours, in the order the swatches show them.
    static let presets: [ThemeColor] = allCases.filter { $0 != .custom }

    var name: LocalizedStringResource {
        switch self {
        case .ink: "Ink"
        case .rose: "Rose"
        case .coral: "Coral"
        case .amber: "Amber"
        case .sage: "Sage"
        case .teal: "Teal"
        case .ocean: "Ocean"
        case .plum: "Plum"
        case .graphite: "Graphite"
        case .custom: "Your colour"
        }
    }

    /// The three colours for a ready-made theme; `nil` for `custom`.
    var palette: ThemePalette? {
        switch self {
        case .ink: ThemePalette(accent: Color(.themeInk), strong: Color(.themeInkStrong), text: Color(.themeInkText))
        case .rose: ThemePalette(accent: Color(.themeRose), strong: Color(.themeRoseStrong), text: Color(.themeRoseText))
        case .coral: ThemePalette(accent: Color(.themeCoral), strong: Color(.themeCoralStrong), text: Color(.themeCoralText))
        case .amber: ThemePalette(accent: Color(.themeAmber), strong: Color(.themeAmberStrong), text: Color(.themeAmberText))
        case .sage: ThemePalette(accent: Color(.themeSage), strong: Color(.themeSageStrong), text: Color(.themeSageText))
        case .teal: ThemePalette(accent: Color(.themeTeal), strong: Color(.themeTealStrong), text: Color(.themeTealText))
        case .ocean: ThemePalette(accent: Color(.themeOcean), strong: Color(.themeOceanStrong), text: Color(.themeOceanText))
        case .plum: ThemePalette(accent: Color(.themePlum), strong: Color(.themePlumStrong), text: Color(.themePlumText))
        case .graphite: ThemePalette(accent: Color(.themeGraphite), strong: Color(.themeGraphiteStrong), text: Color(.themeGraphiteText))
        case .custom: nil
        }
    }
}

/// One theme's colours: `accent` for marks and glyphs, `strong` for fills under white text,
/// `text` for words and links (both AA in light and dark).
nonisolated struct ThemePalette {
    let accent: Color
    let strong: Color
    let text: Color
}
