import Foundation

/// What the beta needs to compare the designs (Batch P), kept on this device only: which days
/// each design was opened on, when the new looks were first shown, and whether feedback was
/// asked for. Nothing is sent anywhere unless the person sends feedback themselves.
@MainActor
struct DesignUsage {
    static let daysKey = "designUsageDays"
    static let introSeenKey = "designIntroSeen"
    static let introSeenAtKey = "designIntroSeenAt"
    static let feedbackAskedKey = "designFeedbackAsked"
    static let allKeys = [daysKey, introSeenKey, introSeenAtKey, feedbackAskedKey]

    let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Notes that `design` was used on `day` (once per day per design).
    func record(_ design: AppDesign, on day: DayKey) {
        var days = stored
        var set = Set(days[design.rawValue] ?? [])
        guard set.insert(day.rawValue).inserted else { return }
        days[design.rawValue] = set.sorted().suffix(400).map(\.self)
        defaults.set(days, forKey: Self.daysKey)
    }

    /// Days each design was used on.
    func dayCounts() -> [AppDesign: Int] {
        Dictionary(uniqueKeysWithValues: AppDesign.allCases.map { ($0, stored[$0.rawValue]?.count ?? 0) })
    }

    /// Ask once, after the new looks have had a few days: three days since they were shown and
    /// at least two days in Daylight or Atlas.
    func shouldAskForFeedback(now: Date) -> Bool {
        guard !defaults.bool(forKey: Self.feedbackAskedKey),
              let shownAt = defaults.object(forKey: Self.introSeenAtKey) as? Date,
              now.timeIntervalSince(shownAt) >= 3 * 86_400 else { return false }
        let counts = dayCounts()
        return (counts[.daylight] ?? 0) + (counts[.atlas] ?? 0) >= 2
    }

    func markIntroSeen(now: Date) {
        defaults.set(true, forKey: Self.introSeenKey)
        if defaults.object(forKey: Self.introSeenAtKey) == nil { defaults.set(now, forKey: Self.introSeenAtKey) }
    }

    var introSeen: Bool { defaults.bool(forKey: Self.introSeenKey) }

    func markFeedbackAsked() { defaults.set(true, forKey: Self.feedbackAskedKey) }

    private var stored: [String: [String]] {
        defaults.dictionary(forKey: Self.daysKey) as? [String: [String]] ?? [:]
    }
}
