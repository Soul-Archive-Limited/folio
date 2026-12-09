import SwiftUI

/// This month so far: each day as a small tile — its photo, a soft fill if something was
/// written, or an empty outline. A count of days, never a streak (SPEC §6.6).
struct TonightMonthStrip: View {
    let today: DayKey

    @Environment(DiaryStore.self) private var store
    @Environment(\.tabRouter) private var router

    var body: some View {
        let month = today.monthKey
        let days = month.days.filter { $0 <= today }
        let firstWeekday = store.settings().firstWeekday ?? store.calendar.firstWeekday
        let markers = store.markers(for: month, firstWeekday: firstWeekday)
        let written = days.filter { markers[$0]?.hasEntries == true }.count
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                Text(today.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).month(.wide)))
                    .folioFont(.headline)
                    .foregroundStyle(.ink)
                Spacer()
                Text("\(written) of \(days.count) days written")
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 8), spacing: 5) {
                ForEach(days, id: \.self) { day in
                    let marker = markers[day]
                    Button { router?.open(.day(day)) } label: {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 9)
                                .fill(marker?.hasEntries == true ? AnyShapeStyle(.accent.opacity(0.22)) : AnyShapeStyle(.hairline))
                            if let photoID = marker?.thumbnailPhotoID {
                                PhotoTile(photoID: photoID, cornerRadius: 9)
                            }
                            Text("\(day.day)")
                                .font(.caption2.weight(.bold).monospacedDigit())
                                .foregroundStyle(marker?.thumbnailPhotoID != nil ? AnyShapeStyle(.white) : AnyShapeStyle(.inkSecondary))
                                .shadow(color: marker?.thumbnailPhotoID != nil ? .black.opacity(0.6) : .clear, radius: 2)
                                .padding(.bottom, 3)
                        }
                        .aspectRatio(3 / 4, contentMode: .fit)
                        .overlay {
                            if day == today {
                                RoundedRectangle(cornerRadius: 9).strokeBorder(.accent, lineWidth: 1.5)
                            }
                        }
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel(DayCellAccessibility.shortLabel(day: day, written: marker?.hasEntries == true))
                }
            }
        }
        .padding(Spacing.m)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
    }
}
