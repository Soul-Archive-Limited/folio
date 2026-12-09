import SwiftUI

/// "How was today?" — the five moods as Folio's own glyphs; the chosen one shows its word.
struct TonightMoodPicker: View {
    @Binding var mood: Mood?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appDesign) private var design

    var body: some View {
        GlassEffectContainer(spacing: Spacing.xs) {
            HStack(spacing: Spacing.xxs) {
                ForEach(Mood.allCases) { option in
                    let isOn = mood == option
                    Button {
                        withAnimation(FolioMotion.interactive(reduceMotion: reduceMotion)) { mood = option }
                    } label: {
                        HStack(spacing: Spacing.xxs) {
                            MoodGlyph(mood: option, size: 22)
                            if isOn {
                                Text(option.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(design == .atlas ? Color.atlasBase : .white)
                                    .lineLimit(1)
                                    .fixedSize()
                                    .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .leading)))
                            }
                        }
                        .padding(.horizontal, isOn ? Spacing.s : Spacing.xs)
                        .frame(minWidth: Spacing.minHitTarget, minHeight: Spacing.minHitTarget)
                        // Atlas: a paper-white pill, as in its preview; Daylight: accent.
                        .background { if isOn { Capsule().fill(design == .atlas ? Color.atlasInk : .accentStrong) } }
                        .contentShape(.capsule)
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel(option.title)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(Spacing.xxs)
            .frame(maxWidth: .infinity)
            .folioGlass(in: .capsule)
        }
        .sensoryFeedback(.selection, trigger: mood)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("How was today?")
    }
}
