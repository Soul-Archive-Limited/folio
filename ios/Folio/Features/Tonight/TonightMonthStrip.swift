import SwiftUI

/// This month so far, under its weekdays: the face you gave each day, else its photo, else a
/// soft circle if something was written. A count of days, never a streak (SPEC §6.6).
struct TonightMonthStrip: View {
    let today: DayKey

    @Environment(DiaryStore.self) private var store
    @Environment(\.tabRouter) private var router

    private static let circle: Double = 32

    var body: some View {
        let month = today.monthKey
        let days = month.days.filter { $0 <= today }
        let firstWeekday = store.settings().firstWeekday ?? store.calendar.firstWeekday
        let grid = month.gridDays(firstWeekday: firstWeekday)
        let leading = grid.firstIndex { $0.monthKey == month } ?? 0
        let markers = store.markers(for: month, firstWeekday: firstWeekday)
        let pixels = store.yearPixels(today.year)
        let written = days.filter { markers[$0]?.hasEntries == true }.count
        VStack(alignment: .leading, spacing: Spacing.m) {
            // The count goes under the month's name when they don't fit side by side.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    title
                    Spacer()
                    count(written, of: days.count)
                }
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title
                    count(written, of: days.count)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: Spacing.xs) {
                // The first week's days are in the grid too, so each set needs its own ids.
                ForEach(0..<7, id: \.self) { column in
                    Text(grid[column].utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.narrow)))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                        .accessibilityHidden(true)
                }
                ForEach(-leading..<0, id: \.self) { _ in Color.clear.accessibilityHidden(true) }
                ForEach(days, id: \.self) { day in
                    cell(day, marker: markers[day], mood: pixels[day.rawValue]?.mood)
                }
            }
        }
        .padding(Spacing.m)
        .modifier(TonightCardSurface())
    }

    private var title: some View {
        Text(today.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).month(.wide)))
            .folioFont(.headline)
            .foregroundStyle(.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private func count(_ written: Int, of days: Int) -> some View {
        Text("\(written) of \(days) days written")
            .folioFont(.callout)
            .foregroundStyle(.inkSecondary)
    }

    private func cell(_ day: DayKey, marker: DayMarker?, mood: Mood?) -> some View {
        let isWritten = marker?.hasEntries == true
        let label = DayCellAccessibility.shortLabel(day: day, written: isWritten)
        return Button { router?.open(.day(day)) } label: {
            VStack(spacing: 3) {
                Group {
                    if let mood {
                        MoodGlyph(mood: mood, size: Self.circle)
                    } else if let photoID = marker?.thumbnailPhotoID {
                        PhotoTile(photoID: photoID, cornerRadius: Self.circle / 2)
                    } else {
                        Circle().fill(isWritten ? AnyShapeStyle(.accent.opacity(0.28)) : AnyShapeStyle(.ink.opacity(0.06)))
                    }
                }
                .frame(width: Self.circle, height: Self.circle)
                .overlay {
                    if day == today { Circle().inset(by: -3).strokeBorder(.accent, lineWidth: 2) }
                }
                Text("\(day.day)")
                    .font(.caption2.weight(day == today ? .bold : .medium).monospacedDigit())
                    .foregroundStyle(day == today ? AnyShapeStyle(.accentText) : AnyShapeStyle(.inkSecondary))
            }
            .frame(maxWidth: .infinity, minHeight: Spacing.minHitTarget)
            .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(mood.map { "\(label), \($0.title)" } ?? label)
    }
}
