import SwiftUI

/// A one-time line under Atlas's month that says how it works (owner: "I didn't understand
/// Atlas"). Closed once, it stays closed on this device.
struct AtlasCoachTip: View {
    @AppStorage("atlasTipDismissed") private var dismissed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The tour explains the same thing; two explanations at once is one too many.
    @Environment(TourModel.self) private var tour: TourModel?

    var body: some View {
        if !dismissed, tour?.isRunning != true {
            HStack(spacing: Spacing.s) {
                Image(.folioSparkle)
                    .foregroundStyle(.accent)
                    .accessibilityHidden(true)
                Text("Each square is a day; a photo means you wrote that day. **Tap any day to open it.**")
                    .folioFont(.callout)
                    .foregroundStyle(.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button("Hide tip", systemImage: "xmark") {
                    withAnimation(FolioMotion.standard(reduceMotion: reduceMotion)) { dismissed = true }
                }
                .labelStyle(.iconOnly)
                .font(.footnote.weight(.bold))
                .foregroundStyle(.inkSecondary)
                .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
            }
            .padding(.leading, Spacing.m)
            .padding(.vertical, Spacing.xxs)
            .folioGlass(in: .rect(cornerRadius: 18))
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }
}
