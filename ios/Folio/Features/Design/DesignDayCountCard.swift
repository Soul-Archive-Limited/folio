import SwiftUI

/// Atlas only (Batch P, owner): what Tonight's "Day N" counts. Each choice shows the number
/// it gives today, so the difference is plain before picking.
struct DesignDayCountCard: View {
    @AppStorage(TonightDayCount.key) private var dayCount: TonightDayCount = .year
    @Environment(DiaryStore.self) private var store

    var body: some View {
        let today = store.today
        let firstPage = store.profileStats().writingSince
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Day number on Tonight")
                .folioFont(.headline)
                .foregroundStyle(.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(TonightDayCount.allCases) { option in
                let number = TonightDayCount.number(option, today: today, firstPage: firstPage)
                Button {
                    dayCount = option
                } label: {
                    HStack(spacing: Spacing.s) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.title).font(.body).foregroundStyle(.ink)
                            Text("Day \(number) \(TonightDayCount.caption(option, today: today))")
                                .font(.footnote)
                                .monospacedDigit()
                                .foregroundStyle(.inkSecondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: dayCount == option ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(dayCount == option ? AnyShapeStyle(.accent) : AnyShapeStyle(.inkTertiary))
                    }
                    .frame(minHeight: Spacing.minHitTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(.pressable)
                .accessibilityAddTraits(dayCount == option ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("design.dayCount.\(option.rawValue)")
            }
        }
        .padding(Spacing.m)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
        .sensoryFeedback(.selection, trigger: dayCount)
    }
}
