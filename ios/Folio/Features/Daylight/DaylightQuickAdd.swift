import Foundation

/// Daylight's "Add a to-do" under a day (Batch P): the same natural dates and times as the
/// To-do bar (SPEC §6.7), but a line with no day of its own goes on the day you're looking at.
/// "Call Mum 6pm" on the 12th is the 12th at 18:00; "Call Mum tomorrow" is still tomorrow, and
/// a plain "Buy flowers" is on the 12th — never the To-do inbox.
nonisolated enum DaylightQuickAdd {
    static func resolve(_ text: String, selected: DayKey, today: DayKey, minutesNow: Int, monthFirst: Bool) -> QuickAddParser.Result {
        if QuickAddParser.namesDay(text, today: today, monthFirst: monthFirst) {
            return QuickAddParser.parse(text, today: today, minutesNow: minutesNow, monthFirst: monthFirst)
        }
        if selected == today {
            // Today keeps the bar's rule: a time that has passed means tomorrow.
            let parsed = QuickAddParser.parse(text, today: today, minutesNow: minutesNow, monthFirst: monthFirst)
            return QuickAddParser.Result(title: parsed.title, day: parsed.day ?? today, minutesFromMidnight: parsed.minutesFromMidnight)
        }
        // Another day: the line's time (if any) on that day, as written.
        let parsed = QuickAddParser.parse(text, today: selected, minutesNow: 0, monthFirst: monthFirst)
        return QuickAddParser.Result(title: parsed.title, day: selected, minutesFromMidnight: parsed.minutesFromMidnight)
    }
}
