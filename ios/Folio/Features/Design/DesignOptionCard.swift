import SwiftUI

/// One design in the picker: its drawing, name, what it's for and who will like it.
struct DesignOptionCard: View {
    let design: AppDesign
    let isSelected: Bool
    let isSuggested: Bool
    let photoID: UUID?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.s) {
                DesignPreviewArt(design: design, photoID: photoID)
                HStack(spacing: Spacing.xs) {
                    Image(systemName: design.symbol).foregroundStyle(.accent)
                    Text(design.title).folioFont(.title2).foregroundStyle(.ink)
                    if isSuggested {
                        Text("Suggested for you")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, Spacing.xs)
                            .padding(.vertical, 3)
                            .background(.accentStrong, in: .capsule)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(isSelected ? AnyShapeStyle(.accent) : AnyShapeStyle(.inkTertiary))
                }
                Text(design.tagline).folioFont(.headline).foregroundStyle(.ink)
                Text(design.goodFor).folioFont(.callout).foregroundStyle(.inkSecondary)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    ForEach(Array(design.features.enumerated()), id: \.offset) { _, feature in
                        Label { Text(feature.text) } icon: { Image(systemName: feature.symbol).font(.caption.weight(.bold)).foregroundStyle(.accent) }
                            .folioFont(.callout)
                            .foregroundStyle(.ink)
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(Spacing.m)
            .contentShape(.rect(cornerRadius: Radius.card))
        }
        .buttonStyle(.pressable)
        .folioGlass(in: .rect(cornerRadius: Radius.card), behindContent: true)
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card).strokeBorder(.accent, lineWidth: isSelected ? 2.5 : 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("design.\(design.rawValue)")
    }
}
