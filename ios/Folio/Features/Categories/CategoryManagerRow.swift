import SwiftUI

/// Colour dot, symbol, name and usage count.
struct CategoryManagerRow: View {
    let category: Category
    let usage: CategoryUsage
    let showsTodo: Bool

    private var count: Int { usage.entries + (showsTodo ? usage.tasks : 0) }

    var body: some View {
        HStack(spacing: Spacing.s) {
            Circle().fill(category.color.color).frame(width: 14, height: 14)
            Image(systemName: category.symbol ?? "tag")
                .frame(width: 24)
                .foregroundStyle(.inkSecondary)
                .accessibilityHidden(true)
            Text(category.name).folioFont(.body).foregroundStyle(.ink)
            Spacer()
            Text("\(count)")
                .folioFont(.callout)
                .monospacedDigit()
                .foregroundStyle(.inkSecondary)
                .accessibilityLabel("^[\(count) item](inflect: true)")
        }
        .frame(minHeight: Spacing.minHitTarget)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit category")
    }
}
