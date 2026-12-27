import Foundation

/// The words one language uses for days and times in a quick-add line. Patterns name their
/// parts (`day`, `month`, `hour`…), so each language can put them in its own order.
nonisolated struct QuickAddLexicon: Sendable {
    enum Kind: Sendable {
        case dayAfterTomorrow, today, tonight, tomorrow, relative, nextWeekOrMonth, weekend, weekday
        case date, numeric
        /// Hours 1–12 with a half of the day ("6pm"), an exact hour ("18 Uhr"), or an hour that
        /// could be morning or evening ("at 7", "6:30").
        case halfDayClock, exactClock, openClock, partOfDay
    }

    struct Pattern: Sendable {
        let kind: Kind
        /// Anchored to the end and to the start of the line.
        let atEnd: NSRegularExpression
        let atStart: NSRegularExpression
    }

    let days: [Pattern]
    let times: [Pattern]
    /// Sunday first, as the start of each name without accents.
    let weekdays: [String]
    /// January first, as the start of each name without accents. Empty when months are numbers.
    let months: [String]
    let numbers: [String: Int]
    /// The starts of the words for week and month; any other unit is days.
    let week: [String]
    let month: [String]
    /// Words for parts of the day, in minutes, longest first.
    let partsOfDay: [(word: String, minutes: Int)]
    /// How the second half of the day starts ("pm", "tarde").
    let afternoon: [String]
    /// "5/11" is 11 May whatever the region (Japanese).
    var monthFirst = false

    /// The language Folio is shown in, not the iPhone's: the hint in the field uses the same words.
    static let current = lexicon(for: Bundle.main.preferredLocalizations.first ?? "en")

    static func lexicon(for language: String) -> QuickAddLexicon {
        switch language.prefix(2) {
        case "de": german
        case "es": spanish
        case "it": italian
        case "pt": portuguese
        case "ja": japanese
        default: english
        }
    }

    /// `spaced`: phrases stand apart from other words (every language here but Japanese).
    static func patterns(_ list: [(Kind, String)], spaced: Bool = true) -> [Pattern] {
        list.compactMap { kind, source in
            let words = spaced ? accentOptional(source) : source
            let end = spaced ? "(?:^|(?<=[\\s,]))(?:\(words))[.!]?$" : "(?<![0-9０-９/:：])(?:\(words))[。！]?$"
            let start = spaced ? "^(?:\(words))(?=$|[\\s,])" : "^(?:\(words))"
            guard let atEnd = try? NSRegularExpression(pattern: end, options: .caseInsensitive),
                  let atStart = try? NSRegularExpression(pattern: start, options: .caseInsensitive) else { return nil }
            return Pattern(kind: kind, atEnd: atEnd, atStart: atStart)
        }
    }

    /// Lets "manana" match "mañana": people often leave accents out when typing fast.
    private static func accentOptional(_ source: String) -> String {
        source.map { character -> String in
            let plain = String(character).folding(options: .diacriticInsensitive, locale: nil)
            return plain == String(character) ? plain : "[\(character)\(plain)]"
        }.joined()
    }

    static func folded(_ word: String) -> String {
        word.folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: nil)
    }

    func number(_ word: String) -> Int? { Int(Self.folded(word)) ?? numbers[Self.folded(word)] }

    func weekday(_ name: String) -> Int? {
        let word = Self.folded(name)
        return weekdays.firstIndex { word.hasPrefix($0) }.map { $0 + 1 }
    }

    func month(_ name: String) -> Int? {
        let word = Self.folded(name)
        return Int(word) ?? months.firstIndex { word.hasPrefix($0) }.map { $0 + 1 }
    }

    func isWeek(_ unit: String) -> Bool { week.contains { Self.folded(unit).hasPrefix($0) } }
    func isMonth(_ unit: String) -> Bool { month.contains { Self.folded(unit).hasPrefix($0) } }
    func isAfternoon(_ half: String) -> Bool { afternoon.contains { Self.folded(half).hasPrefix($0) } }
    func minutes(ofPart part: String) -> Int? {
        let word = Self.folded(part)
        return partsOfDay.first { word.contains($0.word) }?.minutes
    }
}
