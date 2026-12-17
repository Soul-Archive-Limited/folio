import SwiftUI

/// `accent`, `accentStrong` and `accentText` follow the chosen theme colour (December 2026). The
/// Ink assets are named `themeInk…`, so these replace the generated asset symbols one for one;
/// reading `ThemeStore.shared` inside a view's body is what redraws it when the theme changes.
extension Color {
    /// Marks and glyphs.
    static var accent: Color { ThemeStore.shared.palette.accent }
    /// Fills under white text.
    static var accentStrong: Color { ThemeStore.shared.palette.strong }
    /// Words and links (AA on the page).
    static var accentText: Color { ThemeStore.shared.palette.text }
}

extension ShapeStyle where Self == Color {
    static var accent: Color { Color.accent }
    static var accentStrong: Color { Color.accentStrong }
    static var accentText: Color { Color.accentText }
}

extension Color {
    /// A design's own accent (Daylight's lilac, Atlas's ring) while the theme is Ink; the theme
    /// colour once another is chosen, so a pink theme is pink in every design.
    static func themed(_ designColor: Color) -> Color {
        ThemeStore.shared.isTinted ? .accent : designColor
    }
}
