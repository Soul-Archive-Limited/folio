import SwiftUI

/// A titled block in Daylight's day panel: icon, name, an optional count, then its content.
struct DaylightSection<Content: View>: View {
    let title: LocalizedStringKey
    let icon: Image
    var count: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.xs) {
                Label { Text(title) } icon: { icon.foregroundStyle(.accent) }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if let count {
                    Text(count).folioFont(.caption).foregroundStyle(.inkSecondary)
                }
            }
            content
        }
    }
}
