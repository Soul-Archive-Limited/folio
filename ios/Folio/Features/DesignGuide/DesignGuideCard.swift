import SwiftUI

/// The design guide's card (Batch P polish): "Daylight · 2 of 5", the stop's title and one or
/// two lines, progress dots, and Skip / Back / Next (Got it on the last).
struct DesignGuideCard: View {
    let guide: DesignGuideModel
    let step: DesignGuideStep
    let design: AppDesign

    @AccessibilityFocusState private var titleFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack {
                Text("\(design.name) · \(guide.index + 1) of \(guide.steps.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.accentText)
                    .accessibilityIdentifier("designGuide.count")
                Spacer()
                Button("Skip", action: guide.finish)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.inkSecondary)
                    .frame(minHeight: Spacing.minHitTarget - 8)
                    .accessibilityIdentifier("designGuide.skip")
            }
            Text(step.title(in: design))
                .font(.title3.weight(.bold))
                .foregroundStyle(.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($titleFocused)
            Text(step.message(in: design))
                .folioFont(.callout)
                .foregroundStyle(.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Spacing.s) {
                dots
                Spacer()
                GlassEffectContainer(spacing: Spacing.s) {
                    HStack(spacing: Spacing.s) {
                        if guide.index > 0 {
                            Button("Back", action: guide.back).buttonStyle(.glass)
                        }
                        Button(guide.isLast ? "Got it" : "Next", action: guide.next)
                            .buttonStyle(.glassProminent)
                            .tint(.accentStrong)
                            .accessibilityIdentifier("designGuide.next")
                    }
                }
            }
            .padding(.top, Spacing.xxs)
        }
        .padding(Spacing.m)
        .frame(maxWidth: 400)
        .background(SheetSurface().clipShape(.rect(cornerRadius: Radius.card)))
        .folioGlass(in: .rect(cornerRadius: Radius.card))
        .contentShape(.rect(cornerRadius: Radius.card))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("designGuide.card")
        .onAppear { titleFocused = true }
    }

    private var dots: some View {
        HStack(spacing: 6) {
            ForEach(guide.steps.indices, id: \.self) { index in
                Capsule()
                    .fill(index == guide.index ? AnyShapeStyle(.accent) : AnyShapeStyle(.hairline))
                    .frame(width: index == guide.index ? 16 : 6, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}
