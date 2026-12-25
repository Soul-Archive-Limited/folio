import SwiftUI

/// "How was today?" on Tonight: five faces and nothing else until one is chosen; then one
/// optional line and "Keep today as Good" (owner request, December 2026 — before, a greyed-out
/// button and a "Pick one" headline said the same thing twice).
struct TonightCheckInCard: View {
    @Binding var mood: Mood?
    @Binding var line: String
    var lineFocused: FocusState<Bool>.Binding
    let onKeep: () -> Void

    @Environment(\.appDesign) private var design
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Spacing.l) {
            VStack(spacing: Spacing.xxs) {
                Text("How was today?")
                    .folioFont(.title2)
                    .foregroundStyle(.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(mood == nil ? "Tap the face that fits." : "Add a line if you like.")
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
                    .contentTransition(.opacity)
            }
            .multilineTextAlignment(.center)
            MoodFaceRow(mood: $mood, faceSize: 50)
            if let mood { keep(as: mood) }
        }
        .padding(.horizontal, Spacing.m)
        .padding(.vertical, Spacing.xl)
        .frame(maxWidth: .infinity)
        .modifier(TonightCardSurface())
        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: mood == nil)
    }

    private func keep(as mood: Mood) -> some View {
        VStack(spacing: Spacing.m) {
            TextField("One line about today (optional)", text: $line, axis: .vertical)
                .lineLimit(1...4)
                .focused(lineFocused)
                .submitLabel(.done)
                .folioFont(.body)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .frame(minHeight: 52)
                .background(.ink.opacity(0.06), in: .rect(cornerRadius: 16, style: .continuous))
                .accessibilityIdentifier("tonight.line")
            Button(action: onKeep) {
                Text("Keep today as \(mood.title)")
                    .font(.headline)
                    .foregroundStyle(design == .atlas ? Color.atlasBase : .white)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(design == .atlas ? Color.atlasInk : .accentStrong, in: .capsule)
            }
            .buttonStyle(.pressable)
            .accessibilityIdentifier("tonight.keep")
            Text("It's saved as a page on today, like any other.")
                .font(.footnote)
                .foregroundStyle(.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 12)))
    }
}

/// The one surface every card on Tonight sits on, so the page reads as a set.
struct TonightCardSurface: ViewModifier {
    @Environment(\.appDesign) private var design
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        content.background {
            if design == .atlas {
                Color.clear.glassEffect(.regular, in: shape)
            } else {
                shape.fill(.ultraThinMaterial)
                    .overlay { shape.fill(.daylightSheet.opacity(colorScheme == .dark ? 0.6 : 0.72)) }
                    .overlay { shape.strokeBorder(.white.opacity(colorScheme == .dark ? 0.1 : 0.7), lineWidth: 1) }
                    .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.06), radius: 18, y: 8)
            }
        }
    }
}
