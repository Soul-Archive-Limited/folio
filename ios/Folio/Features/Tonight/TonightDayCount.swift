import SwiftUI

/// What "Day N" counts on Atlas's Tonight (Batch P, owner): the day of the year, or the days
/// you've kept Folio, counted from your first page. Device-only, like the design itself.
enum TonightDayCount: String, CaseIterable, Identifiable {
    case year, folio

    static let key = "tonightDayCount"

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .year: "Day of the year"
        case .folio: "Days with Folio"
        }
    }

    var detail: LocalizedStringKey {
        switch self {
        case .year: "Day 342 of 2026"
        case .folio: "Counted from your first page"
        }
    }

    /// The number for `today`. With Folio, the first page's day is day 1 (no pages yet: day 1).
    static func number(_ count: TonightDayCount, today: DayKey, firstPage: DayKey?) -> Int {
        switch count {
        case .year:
            return (DayKey(year: today.year, month: 1, day: 1).map { $0.days(to: today) } ?? 0) + 1
        case .folio:
            guard let firstPage, firstPage <= today else { return 1 }
            return firstPage.days(to: today) + 1
        }
    }

    /// The line under the number, so it's never unclear what it counts.
    static func caption(_ count: TonightDayCount, today: DayKey) -> String {
        switch count {
        case .year: String(localized: "of \(String(today.year))")
        case .folio: String(localized: "with Folio")
        }
    }
}
