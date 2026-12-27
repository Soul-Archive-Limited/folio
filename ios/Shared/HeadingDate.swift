import Foundation

extension FormatStyle where Self == Date.FormatStyle {
    /// For a date that stands alone as a heading or label: "Octubre", "Giovedì 22 ottobre". Spanish,
    /// Italian and Portuguese write these small inside a sentence, so sentences use a plain style.
    nonisolated static func heading(timeZone: TimeZone = .gmt) -> Date.FormatStyle {
        Date.FormatStyle(timeZone: timeZone, capitalizationContext: .beginningOfSentence)
    }
}
