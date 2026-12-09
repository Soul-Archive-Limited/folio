import SwiftUI

/// "How was today?" on Tonight (Batch P polish, from the approved previews): the mood glyphs,
/// one optional line and "Keep today as Good". Daylight shows the chosen mood as a big word on
/// a frosted card with a dark button; Atlas keeps it quieter on dark glass with a paper-white
/// button. Moods are Folio's ring glyphs, never faces (SPEC §3.4).
struct TonightCheckInCard: View {
    @Binding var mood: Mood?
    @Binding var line: String
    var lineFocused: FocusState<Bool>.Binding
    let onKeep: () -> Void

    @Environment(\.appDesign) private var design
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: design == .atlas ? .center : .leading, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: 0) {
                Text("How was today?")
                    .font(design == .atlas ? .headline : .subheadline.weight(.semibold))
                    .foregroundStyle(design == .atlas ? AnyShapeStyle(.ink) : AnyShapeStyle(.inkSecondary))
                if design != .atlas {
                    Text(mood?.title ?? String(localized: "Pick one"))
                        .font(.system(size: 56, weight: .bold))
                        .tracking(-2)
                        .foregroundStyle(mood == nil ? AnyShapeStyle(.inkTertiary) : AnyShapeStyle(.daylightInk))
                        .contentTransition(.opacity)
                        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: mood)
                        .accessibilityHidden(true)
                }
            }
            TonightMoodPicker(mood: $mood)
            TextField("One line about today (optional)", text: $line, axis: .vertical)
                .lineLimit(1...4)
                .focused(lineFocused)
                .submitLabel(.done)
                .folioFont(.body)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .frame(minHeight: 52)
                .background(fieldFill, in: .rect(cornerRadius: 16, style: .continuous))
                .accessibilityIdentifier("tonight.line")
            Button(action: onKeep) {
                Text(mood.map { String(localized: "Keep today as \($0.title)") } ?? String(localized: "Pick how it felt"))
                    .font(.headline)
                    .foregroundStyle(design == .atlas ? Color.atlasBase : Color.daylightPage)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(design == .atlas ? Color.atlasInk : Color.daylightInk, in: .capsule)
                    .opacity(mood == nil ? 0.35 : 1)
            }
            .buttonStyle(.pressable)
            .disabled(mood == nil)
            .accessibilityIdentifier("tonight.keep")
            Text("It's saved as a page on today, like any other.")
                .font(.footnote)
                .foregroundStyle(.inkSecondary)
                .frame(maxWidth: .infinity)
        }
        .padding(Spacing.l)
        .background { card }
    }

    private var fieldFill: AnyShapeStyle {
        design == .atlas ? AnyShapeStyle(.white.opacity(0.08)) : AnyShapeStyle(.daylightSheet.opacity(0.6))
    }

    @ViewBuilder private var card: some View {
        let shape = RoundedRectangle(cornerRadius: 34, style: .continuous)
        if design == .atlas {
            Color.clear.glassEffect(.regular, in: shape)
        } else {
            shape.fill(.ultraThinMaterial)
                .overlay { shape.fill(.daylightSheet.opacity(colorScheme == .dark ? 0.55 : 0.3)) }
                .overlay { shape.strokeBorder(.white.opacity(colorScheme == .dark ? 0.12 : 0.75), lineWidth: 1) }
                .shadow(color: .daylightLilac.opacity(0.4), radius: 30, y: 16)
        }
    }
}
