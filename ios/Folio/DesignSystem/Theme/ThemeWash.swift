import SwiftUI

/// A soft wash of the theme colour over a design's background, strongest at the top, so a
/// pink or green theme reads in the page itself, not only in buttons (owner request). Ink, the
/// default, adds nothing: each design already has its own colour.
struct ThemeWash: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let store = ThemeStore.shared
        if store.isTinted {
            let dark = colorScheme == .dark
            LinearGradient(colors: [store.palette.accent.opacity(dark ? 0.2 : 0.16),
                                    store.palette.accent.opacity(dark ? 0.08 : 0.06)],
                           startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
