import Foundation

/// Tonight's check-in (Batch P, Daylight and Atlas): how the day felt and one line, kept as an
/// ordinary page on today — so it syncs, shows on the calendar, in Journal and Year in Pixels,
/// and can be edited or deleted like any other page. The id of the page it made is remembered
/// on this device, so the tab shows "Kept" until tomorrow.
@MainActor
struct TonightCheckIn {
    static let keptKey = "tonightKeptPages"

    let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// The page kept tonight, if it's still there (not deleted, moved or trashed).
    func keptEntry(on day: DayKey, store: DiaryStore) -> Entry? {
        guard let raw = stored[day.rawValue], let id = UUID(uuidString: raw),
              let entry = store.entry(id: id), entry.dayKey == day.rawValue else { return nil }
        return entry
    }

    /// Saves the check-in as a page on `day` at `minutes` past midnight.
    @discardableResult
    func keep(mood: Mood, line: String, on day: DayKey, minutes: Int?, store: DiaryStore) throws(StoreError) -> Entry {
        let text = line.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry = try store.createEntry(title: Self.title(for: mood), body: text, day: day, minutesFromMidnight: minutes)
        store.setMood(entry, mood)
        var kept = stored.filter { $0.key >= day.adding(days: -7).rawValue }
        kept[day.rawValue] = entry.id.uuidString
        defaults.set(kept, forKey: Self.keptKey)
        return entry
    }

    /// The kept page's title: plain words, never a score.
    static func title(for mood: Mood) -> String {
        switch mood {
        case .heavy: String(localized: "A rough day")
        case .low: String(localized: "A low day")
        case .steady: String(localized: "An okay day")
        case .good: String(localized: "A good day")
        case .bright: String(localized: "A great day")
        }
    }

    private var stored: [String: String] {
        defaults.dictionary(forKey: Self.keptKey) as? [String: String] ?? [:]
    }
}
