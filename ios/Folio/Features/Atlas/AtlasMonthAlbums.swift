import SwiftUI

/// Journal → Months in Atlas (Batch P): every month you wrote in, newest first, as a photo
/// album cover with its whole name. Tap a month to open it on the calendar.
struct AtlasMonthAlbums: View {
    @Environment(DiaryStore.self) private var store
    @Environment(\.tabRouter) private var router

    var body: some View {
        let firstWeekday = store.settings().firstWeekday ?? store.calendar.firstWeekday
        let current = store.today.monthKey
        let months = Self.months(store: store, current: current)
        LazyVStack(spacing: Spacing.s) {
            ForEach(months, id: \.self) { month in
                let counts = AtlasCover.counts(for: month, store: store, firstWeekday: firstWeekday)
                Button { router?.open(.month(month)) } label: {
                    ZStack(alignment: .bottomLeading) {
                        AtlasCoverImage(photoID: AtlasCover.photoID(for: month, store: store, firstWeekday: firstWeekday))
                        VStack(alignment: .leading, spacing: 0) {
                            Text(month.year == current.year ? "" : String(month.year))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.8))
                            AtlasMonthName(month: month, size: 72)
                        }
                        .padding(Spacing.m)
                    }
                    .overlay(alignment: .topLeading) {
                        Text(String(AttributedString(localized: "^[\(counts.pages) page](inflect: true)").characters))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, Spacing.xs)
                            .padding(.vertical, 5)
                            .glassEffect(.regular, in: .capsule)
                            .padding(Spacing.s)
                    }
                    .frame(height: 190)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: 26))
                    .contentShape(.rect(cornerRadius: 26))
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("\(month.firstDay.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).month(.wide).year())), \(counts.pages) pages")
                .accessibilityHint("Opens the month")
            }
        }
        .padding(.horizontal, Spacing.sideMargin)
    }

    /// This month, then every earlier month with a page, newest first (at most 10 years back).
    static func months(store: DiaryStore, current: MonthKey) -> [MonthKey] {
        let written = Set(store.allEntries().compactMap { $0.day?.monthKey }).filter { $0 <= current }
        let floor = current.adding(months: -120)
        return ([current] + written.filter { $0 != current && $0 >= floor }.sorted(by: >))
    }
}
