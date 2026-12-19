import SwiftUI
import Testing
import UIKit
@testable import Folio

/// A colour-wheel theme crashed build 168 on a tester's iPhone (December 2026): its colours are
/// `UIColor` dynamic providers, and iOS resolves them off the main thread while drawing. These
/// resolve every theme colour on a background thread, as the system does.
@Suite("Theme colours resolve on any thread")
struct ThemeColorThreadingTests {
    @Test("A colour-wheel palette resolves on a background thread")
    func customPaletteResolvesOffMain() async {
        let palette = CustomThemePalette.palette(for: CustomThemePalette.RGB(red: 0.9, green: 0.25, blue: 0.5))
        let colors = [UIColor(palette.accent), UIColor(palette.strong), UIColor(palette.text)]
        let resolved = await Task.detached {
            colors.map { color in
                [UIUserInterfaceStyle.light, .dark].map { style in
                    color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
                }
            }
        }.value
        #expect(resolved.count == 3)
    }

    @MainActor
    @Test("Every ready-made theme resolves on a background thread")
    func presetsResolveOffMain() async {
        let colors = ThemeColor.presets.compactMap(\.palette).flatMap { [UIColor($0.accent), UIColor($0.strong), UIColor($0.text)] }
        #expect(colors.count == ThemeColor.presets.count * 3)
        let resolved = await Task.detached {
            colors.map { $0.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)) }
        }.value
        #expect(resolved.count == colors.count)
    }
}
