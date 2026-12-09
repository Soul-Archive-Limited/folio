import SwiftUI

/// The round Profile button on Daylight's and Atlas's calendar headers (Batch P polish). Shows
/// only where the tab bar has no Profile tab; the tour's last step points at it.
struct ProfileButton: View {
    var foreground: Color = .ink

    @Environment(\.openProfile) private var openProfile
    @Environment(TourModel.self) private var tour: TourModel?

    var body: some View {
        if let openProfile {
            Button("Profile", image: .folioProfile) { openProfile() }
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(foreground)
                .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityIdentifier("calendar.profile")
                .tourAnchor(.profile, tour)
                .designGuideAnchor(.profile)
        }
    }
}
