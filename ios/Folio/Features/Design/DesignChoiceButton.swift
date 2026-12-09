import SwiftUI

/// One design in the picker's row of phones (Batch P): the phone, then a round check and the
/// name under it. Tapping applies the design at once.
struct DesignChoiceButton: View {
    let design: AppDesign
    let photoIDs: [UUID]
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.xs) {
                DesignPhoneMini(design: design, photoIDs: photoIDs, isSelected: isSelected)
                HStack(spacing: 5) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? AnyShapeStyle(.accent) : AnyShapeStyle(.inkTertiary))
                        .contentTransition(.symbolEffect(.replace))
                    Text(design.title)
                        .font(.subheadline.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(isSelected ? AnyShapeStyle(.ink) : AnyShapeStyle(.inkSecondary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(minHeight: Spacing.minHitTarget)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(design.title)
        .accessibilityValue(isSelected ? Text("In use") : Text(""))
        .accessibilityHint("Switches Folio to this design. Your diary doesn't change.")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("design.\(design.rawValue)")
    }
}
