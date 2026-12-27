import Foundation

/// Reads a date and time out of a quick-add line (SPEC §6.7, natural dates in Batch I):
/// "Call Mum tomorrow 6pm" is "Call Mum", tomorrow at 18:00. Recognised phrases:
/// - days: today, tonight, tomorrow (tmrw), day after tomorrow, in/after N days|weeks|months
///   (digits or a…twelve), next week, next month, this weekend / weekend, [on|this|next] Monday…
///   (or Mon…), on 5 Nov, 5th of November, November 5, 5/11 (day first, or month first in the
///   US), with an optional year;
/// - times: 6pm, 6:30 pm, 18:30, 18.30, at 7, noon / midday, morning, afternoon, evening.
/// Phrases count only at the start or end of the line, so "Today's papers" or "Read Monday
/// notes" stay as typed. A bare "at 7" is the next 7 o'clock that hasn't passed (morning or
/// evening); a time with no day is today, or tomorrow once it has passed. "Next Monday" is the
/// first Monday after today; "Monday" / "on Monday" is today when it is Monday.
///
/// The words above are English; `QuickAddLexicon` has the same phrases for every language Folio speaks.
nonisolated enum QuickAddParser {
    struct Result: Equatable {
        let title: String
        let day: DayKey?
        var minutesFromMidnight: Int?
    }

    /// Back-compatible form without a clock: dates only resolve against `today`.
    static func parse(_ text: String, today: DayKey) -> Result {
        parse(text, today: today, minutesNow: 0, monthFirst: false)
    }

    static func parse(_ text: String, now: Date, calendar: Calendar, locale: Locale = .current) -> Result {
        let today = DayKey(date: now, calendar: calendar)
        let parts = calendar.dateComponents([.hour, .minute], from: now)
        return parse(text, today: today, minutesNow: (parts.hour ?? 0) * 60 + (parts.minute ?? 0),
                     monthFirst: locale.region == .unitedStates)
    }

    /// Whether the line names a day of its own ("today", "Friday", "12 Dec") — as opposed to
    /// only a time, or nothing. Daylight's add-under-a-day uses it (Batch P).
    static func namesDay(_ text: String, today: DayKey, monthFirst: Bool, lexicon: QuickAddLexicon = .current) -> Bool {
        var rest = text.precomposedStringWithCanonicalMapping.trimmingCharacters(in: .whitespacesAndNewlines)
        var day: DayKey?
        var time: TimeMatch?
        for _ in 0..<3 {
            guard let match = peel(rest, today: today, monthFirst: monthFirst, lexicon: lexicon, wantsDay: day == nil, wantsTime: time == nil) else { break }
            let remaining = match.remaining.trimmingCharacters(in: .whitespacesAndNewlines.union(.init(charactersIn: ",、")))
            guard !remaining.isEmpty else { break }
            rest = remaining
            if let found = match.day { day = found }
            if let found = match.time { time = found }
        }
        return day != nil
    }

    static func parse(_ text: String, today: DayKey, minutesNow: Int, monthFirst: Bool, lexicon: QuickAddLexicon = .current) -> Result {
        var rest = text.precomposedStringWithCanonicalMapping.trimmingCharacters(in: .whitespacesAndNewlines)
        var day: DayKey?
        var time: TimeMatch?
        // Up to three phrases (e.g. "next Monday" + "at 7"), peeled from either end.
        for _ in 0..<3 {
            guard let match = peel(rest, today: today, monthFirst: monthFirst, lexicon: lexicon, wantsDay: day == nil, wantsTime: time == nil) else { break }
            let remaining = match.remaining.trimmingCharacters(in: .whitespacesAndNewlines.union(.init(charactersIn: ",、")))
            // Never eat the whole line: "Tomorrow" alone is a task called "Tomorrow".
            guard !remaining.isEmpty else { break }
            rest = remaining
            if let found = match.day { day = found }
            if let found = match.time { time = found }
        }
        guard day != nil || time != nil else { return Result(title: rest, day: nil, minutesFromMidnight: nil) }
        var resolvedDay = day ?? today
        var minutes: Int?
        if let time {
            let candidates = time.candidates
            if resolvedDay == today {
                if let future = candidates.first(where: { $0 > minutesNow }) {
                    minutes = future
                } else {
                    minutes = candidates.first
                    if day == nil { resolvedDay = today.adding(days: 1) }
                }
            } else {
                minutes = time.preferred
            }
        }
        return Result(title: rest, day: resolvedDay, minutesFromMidnight: minutes)
    }

    // MARK: - Matching

    struct TimeMatch: Equatable {
        /// Possible readings in minutes, in the order to try ("at 7" → 07:00, 19:00).
        let candidates: [Int]
        /// The reading for another day: 1–6 o'clock → afternoon, 7–11 → morning.
        let preferred: Int
    }

    private struct Peeled {
        let remaining: String
        let day: DayKey?
        let time: TimeMatch?
    }

    private static func peel(_ text: String, today: DayKey, monthFirst: Bool, lexicon: QuickAddLexicon,
                             wantsDay: Bool, wantsTime: Bool) -> Peeled? {
        for atEnd in [true, false] {
            if wantsTime, let (range, time) = firstMatch(lexicon.times, in: text, atEnd: atEnd, read: { readTime($0, $1, lexicon: lexicon) }) {
                return Peeled(remaining: text.replacingCharacters(in: range, with: " "), day: nil, time: time)
            }
            if wantsDay, let (range, found) = firstMatch(lexicon.days, in: text, atEnd: atEnd, read: {
                readDay($0, $1, today: today, monthFirst: monthFirst || lexicon.monthFirst, lexicon: lexicon)
            }) {
                // "tonight" brings a time with it; "tomorrow morning" is two phrases.
                return Peeled(remaining: text.replacingCharacters(in: range, with: " "), day: found.day, time: found.time)
            }
        }
        return nil
    }

    /// The named parts of a match, in lower case. A second spelling of a part ends in "2".
    private struct Parts {
        let text: NSString
        let match: NSTextCheckingResult

        subscript(_ name: String) -> String? {
            for name in [name, name + "2"] {
                let range = match.range(withName: name)
                if range.location != NSNotFound { return text.substring(with: range).lowercased() }
            }
            return nil
        }
    }

    private static func firstMatch<T>(_ patterns: [QuickAddLexicon.Pattern], in text: String, atEnd: Bool,
                                      read: (QuickAddLexicon.Kind, Parts) -> T?) -> (Range<String.Index>, T)? {
        let ns = text as NSString
        for pattern in patterns {
            let expression = atEnd ? pattern.atEnd : pattern.atStart
            guard let match = expression.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)),
                  let range = Range(match.range, in: text),
                  let value = read(pattern.kind, Parts(text: ns, match: match)) else { continue }
            return (range, value)
        }
        return nil
    }

    // MARK: - Days

    private struct DayMatch {
        let day: DayKey
        var time: TimeMatch?
    }

    private static func readDay(_ kind: QuickAddLexicon.Kind, _ parts: Parts, today: DayKey, monthFirst: Bool,
                                lexicon: QuickAddLexicon) -> DayMatch? {
        let year = parts["year"].flatMap(lexicon.number).map { $0 < 100 ? 2000 + $0 : $0 }
        switch kind {
        case .dayAfterTomorrow:
            return DayMatch(day: today.adding(days: 2))
        case .today:
            return DayMatch(day: today)
        case .tonight:
            return DayMatch(day: today, time: TimeMatch(candidates: [20 * 60], preferred: 20 * 60))
        case .tomorrow:
            return DayMatch(day: today.adding(days: 1))
        case .relative:
            guard let n = parts["count"].flatMap(lexicon.number), n > 0, n <= 400, let unit = parts["unit"] else { return nil }
            if lexicon.isMonth(unit) { return addingMonths(n, to: today).map { DayMatch(day: $0) } }
            return DayMatch(day: today.adding(days: lexicon.isWeek(unit) ? 7 * n : n))
        case .nextWeekOrMonth:
            guard let unit = parts["unit"] else { return nil }
            return lexicon.isWeek(unit) ? DayMatch(day: today.adding(days: 7)) : addingMonths(1, to: today).map { DayMatch(day: $0) }
        case .weekend:
            // Saturday, or today when it already is the weekend.
            let wd = today.weekday
            return DayMatch(day: wd == 7 || wd == 1 ? today : today.adding(days: 7 - wd))
        case .weekday:
            guard let target = parts["weekday"].flatMap(lexicon.weekday) else { return nil }
            if parts["nextWeek"] != nil {
                // "来週の金曜日" is the Friday of the week that starts next Monday.
                let toMonday = 7 - (today.weekday + 5) % 7
                return DayMatch(day: today.adding(days: toMonday + (target + 5) % 7))
            }
            var ahead = (target - today.weekday + 7) % 7
            if parts["next"] != nil, ahead == 0 { ahead = 7 }
            return DayMatch(day: today.adding(days: ahead))
        case .date:
            guard let d = parts["day"].flatMap(lexicon.number), let m = parts["month"].flatMap(lexicon.month) else { return nil }
            return dated(day: d, month: m, year: year, today: today).map { DayMatch(day: $0) }
        case .numeric:
            guard let a = parts["first"].flatMap(lexicon.number), let b = parts["second"].flatMap(lexicon.number) else { return nil }
            return dated(day: monthFirst ? b : a, month: monthFirst ? a : b, year: year, today: today).map { DayMatch(day: $0) }
        case .halfDayClock, .exactClock, .openClock, .partOfDay:
            return nil
        }
    }

    /// A day and month (and maybe year); without a year, the next time that date comes round.
    private static func dated(day: Int, month: Int, year: Int?, today: DayKey) -> DayKey? {
        if let year { return DayKey(year: year, month: month, day: day) }
        return [today.year, today.year + 1].lazy
            .compactMap { DayKey(year: $0, month: month, day: day) }
            .first { !($0 < today) }
    }

    private static func addingMonths(_ n: Int, to day: DayKey) -> DayKey? {
        let total = day.year * 12 + (day.month - 1) + n
        let year = total / 12, month = total % 12 + 1
        let lastDay = MonthKey(year: year, month: month).dayCount
        return DayKey(year: year, month: month, day: min(day.day, lastDay))
    }

    // MARK: - Times

    private static func readTime(_ kind: QuickAddLexicon.Kind, _ parts: Parts, lexicon: QuickAddLexicon) -> TimeMatch? {
        func fixed(_ minutes: Int) -> TimeMatch { TimeMatch(candidates: [minutes], preferred: minutes) }
        if kind == .partOfDay { return parts["part"].flatMap(lexicon.minutes(ofPart:)).map(fixed) }
        guard let hour = parts["hour"].flatMap(lexicon.number), (0...23).contains(hour) else { return nil }
        let minute = parts["halfPast"] != nil ? 30 : parts["minute"].flatMap(lexicon.number) ?? 0
        guard (0...59).contains(minute) else { return nil }
        switch kind {
        case .halfDayClock:
            guard (1...12).contains(hour), let half = parts["half"] else { return nil }
            return fixed((hour % 12 + (lexicon.isAfternoon(half) ? 12 : 0)) * 60 + minute)
        case .exactClock:
            return fixed(hour * 60 + minute)
        case .openClock:
            if hour == 0 || hour >= 12 { return fixed(hour * 60 + minute) }
            // 1–11 with no half of the day: morning or evening, whichever comes next.
            let morning = hour * 60 + minute, evening = (hour + 12) * 60 + minute
            return TimeMatch(candidates: [morning, evening], preferred: hour <= 6 ? evening : morning)
        default:
            return nil
        }
    }
}

nonisolated extension QuickAddParser.Result {
    /// The live chip's words: "Tomorrow · 18:00", "Mon 2 Nov", "Today · 19:30".
    func summary(today: DayKey) -> String? {
        guard let day else { return nil }
        let dayText: String
        switch today.days(to: day) {
        case 0: dayText = String(localized: "Today")
        case 1: dayText = String(localized: "Tomorrow")
        default:
            let style = Date.FormatStyle(timeZone: .gmt).weekday(.abbreviated).day().month(.abbreviated)
            dayText = day.year == today.year ? day.utcDate.formatted(style) : day.utcDate.formatted(style.year())
        }
        guard let minutes = minutesFromMidnight else { return dayText }
        let time = String(format: "%02d:%02d", minutes / 60, minutes % 60)
        return "\(dayText) · \(time)"
    }
}
