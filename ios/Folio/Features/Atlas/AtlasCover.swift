import Foundation

/// The photo that stands for a month in Atlas (Batch P): the latest day with a photo, read
/// from the calendar's cached day markers, so covers cost nothing extra.
enum AtlasCover {
    static func photoID(for month: MonthKey, store: DiaryStore, firstWeekday: Int) -> UUID? {
        let markers = store.markers(for: month, firstWeekday: firstWeekday)
        return month.days.reversed().lazy.compactMap { markers[$0]?.thumbnailPhotoID }.first
    }

    /// Pages and days written in a month, for the cover's small line.
    static func counts(for month: MonthKey, store: DiaryStore, firstWeekday: Int) -> (pages: Int, days: Int) {
        let markers = store.markers(for: month, firstWeekday: firstWeekday)
        let days = month.days.compactMap { markers[$0] }.filter(\.hasEntries)
        return (days.reduce(0) { $0 + $1.entryCount }, days.count)
    }
}
