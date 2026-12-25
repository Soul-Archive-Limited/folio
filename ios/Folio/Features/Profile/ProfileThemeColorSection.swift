import SwiftUI

/// Profile → Appearance → Theme colour (owner request, December 2026): Folio's Ink, eight more
/// ready-made colours, or any colour from the colour wheel. Buttons, highlights and a soft wash
/// over the background follow it in every design, on every device signed in to the account.
struct ProfileThemeColorSection: View {
    private let store = ThemeStore.shared
    @State private var wheelColor: Color = ThemeStore.shared.customColor

    @Environment(\.horizontalSizeClass) private var sizeClass

    /// Ten circles: two full rows of five on iPhone, one row on iPad.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Spacing.xs), count: sizeClass == .regular ? 10 : 5)
    }

    var body: some View {
        Section {
            LazyVGrid(columns: columns, spacing: Spacing.s) {
                ForEach(ThemeColor.presets) { color in
                    swatch(color)
                }
                wheel
            }
            .padding(.vertical, Spacing.s)
            .onChange(of: wheelColor) { _, color in store.chooseCustom(color) }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("profile.themeColors")
        } header: {
            Text("Theme colour")
        } footer: {
            Text("\(Text(store.choice.name).bold()). Buttons, highlights and a soft wash over the background take this colour, in every design.")
        }
    }

    private func swatch(_ color: ThemeColor) -> some View {
        let selected = store.choice == color
        return Button {
            withAnimation(.snappy) { store.choose(color) }
        } label: {
            Circle()
                .fill(color.palette?.accent ?? .clear)
                .frame(width: 36, height: 36)
                .overlay { if selected { Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(.white) } }
                .padding(4)
                .overlay { Circle().strokeBorder(selected ? Color.ink : .clear, lineWidth: 2) }
                .frame(minWidth: Spacing.minHitTarget, minHeight: Spacing.minHitTarget)
                .contentShape(.circle)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(Text(color.name))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("theme.\(color.rawValue)")
    }

    /// The colour wheel: the system picker, shown as a rainbow ring (or the picked colour).
    private var wheel: some View {
        let selected = store.choice == .custom
        return ColorPicker(selection: $wheelColor, supportsOpacity: false) {
            Text(ThemeColor.custom.name)
        }
        .labelsHidden()
        .frame(width: 36, height: 36)
        .padding(4)
        .overlay { Circle().strokeBorder(selected ? Color.ink : .clear, lineWidth: 2) }
        .frame(minWidth: Spacing.minHitTarget, minHeight: Spacing.minHitTarget)
        .accessibilityLabel(Text("Choose any colour"))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("theme.custom")
    }
}
