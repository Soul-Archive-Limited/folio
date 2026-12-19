import SwiftUI

/// The chosen theme colour, synced with the account (`LookSettings`). `Color.accent` and friends read it,
/// so SwiftUI redraws every view that uses them when it changes.
@Observable
final class ThemeStore {
    static let shared = ThemeStore()

    nonisolated static let choiceKey = "themeColor"
    nonisolated static let customKey = "themeCustomColor"

    private(set) var choice: ThemeColor
    /// The colour-wheel colour, kept even while a ready-made one is chosen.
    private(set) var custom: CustomThemePalette.RGB
    private(set) var palette: ThemePalette

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let (choice, custom) = Self.stored(in: defaults)
        (self.choice, self.custom) = (choice, custom)
        palette = choice.palette ?? CustomThemePalette.palette(for: custom)
    }

    /// After the theme arrives from another device or is cleared on sign-out.
    func reload() {
        (choice, custom) = Self.stored(in: defaults)
        palette = choice.palette ?? CustomThemePalette.palette(for: custom)
    }

    private static func stored(in defaults: UserDefaults) -> (ThemeColor, CustomThemePalette.RGB) {
        let choice = defaults.string(forKey: choiceKey).flatMap(ThemeColor.init(rawValue:)) ?? .ink
        let custom = defaults.string(forKey: customKey).flatMap(CustomThemePalette.RGB.init(hex:))
            ?? CustomThemePalette.RGB(red: 0.84, green: 0.2, blue: 0.42)
        return (choice, custom)
    }

    /// Whether a colour other than Folio's own Ink is in use (the background then takes a wash of it).
    var isTinted: Bool { choice != .ink }

    func choose(_ color: ThemeColor) {
        guard color != choice else { return }
        choice = color
        defaults.set(color.rawValue, forKey: Self.choiceKey)
        palette = color.palette ?? CustomThemePalette.palette(for: custom)
    }

    /// A colour from the colour wheel; it becomes the theme.
    func chooseCustom(_ color: Color) {
        let rgb = CustomThemePalette.RGB(color)
        custom = rgb
        defaults.set(rgb.hex, forKey: Self.customKey)
        choice = .custom
        defaults.set(ThemeColor.custom.rawValue, forKey: Self.choiceKey)
        palette = CustomThemePalette.palette(for: rgb)
    }

    var customColor: Color { custom.color }
}
