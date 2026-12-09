import SwiftUI

/// A titled block in Daylight's day sheet: a small-caps label ("JOURNAL"), an optional
/// trailing control, then its content (Batch P polish, from the approved preview).
struct DaylightSection<Trailing: View, Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder var trailing: Trailing
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Text(title)
                    .textCase(.uppercase)
                    .font(.caption.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(.daylightLabel)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                trailing
            }
            .frame(minHeight: 28)
            content
        }
    }
}

extension DaylightSection where Trailing == EmptyView {
    init(title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.trailing = EmptyView()
        self.content = content()
    }
}
