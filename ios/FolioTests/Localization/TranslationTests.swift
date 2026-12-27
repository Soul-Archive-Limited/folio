import Foundation
import Testing
@testable import Folio

@Suite("Folio in every language")
@MainActor struct TranslationTests {
    nonisolated static let languages = ["de", "es", "it", "pt-BR", "ja"]

    static func bundle(_ language: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }

    static func table(_ language: String) throws -> [String: String] {
        let url = try #require(bundle(language).url(forResource: "Localizable", withExtension: "strings"))
        return try #require(NSDictionary(contentsOf: url) as? [String: String])
    }

    /// Texts with a one/many form. Japanese has none, so it has no such file.
    static func plurals(_ language: String) throws -> Set<String> {
        guard let url = try bundle(language).url(forResource: "Localizable", withExtension: "stringsdict") else { return [] }
        return Set(try #require(NSDictionary(contentsOf: url) as? [String: Any]).keys)
    }

    @Test("Folio offers English and every translation, and picks English for anyone else")
    func offered() {
        #expect(Set(Bundle.main.localizations).isSuperset(of: Self.languages + ["en"]))
        let offered = Bundle.main.localizations
        #expect(Bundle.preferredLocalizations(from: offered, forPreferences: ["en-GB", "de-DE"]).first == "en")
        #expect(Bundle.preferredLocalizations(from: offered, forPreferences: ["de-AT"]).first == "de")
        #expect(Bundle.preferredLocalizations(from: offered, forPreferences: ["es-MX"]).first == "es")
    }

    @Test("Every language has the same texts", arguments: languages)
    func complete(_ language: String) throws {
        let keys = try Set(Self.table(language).keys).union(Self.plurals(language))
        let german = try Set(Self.table("de").keys).union(Self.plurals("de"))
        #expect(keys == german)
        #expect(keys.count > 1000)
    }

    @Test("One and many read right")
    func counts() throws {
        func pages(_ count: Int, _ language: String) throws -> String {
            try String(localized: "\(count) pages", bundle: Self.bundle(language), locale: Locale(identifier: language))
        }
        #expect(try pages(1, "de") == "1 Seite")
        #expect(try pages(4, "de") == "4 Seiten")
        #expect(try pages(4, "es") == "4 páginas")
        #expect(try pages(1, "it") == "1 pagina")
        #expect(try pages(4, "ja") == "4ページ")
        func thisMonth(_ count: Int, _ month: String, _ language: String) throws -> String {
            try String(AttributedString(localized: "^[\(count) page](inflect: true) this \(month)", bundle: Self.bundle(language),
                                        locale: Locale(identifier: language)).characters)
        }
        #expect(try thisMonth(1, "Dezember", "de") == "1 Seite im Dezember")
        #expect(try thisMonth(6, "diciembre", "es") == "6 páginas en diciembre")
        #expect(try thisMonth(6, "12月", "ja") == "12月は6ページ")
    }

    @Test("A date used as a heading starts with a capital; inside a sentence it doesn't")
    func headings() {
        let day = DayKey(rawValue: "2026-10-22")!.utcDate
        func heading(_ language: String) -> String {
            day.formatted(.heading().weekday(.wide).day().month(.wide).locale(Locale(identifier: language)))
        }
        #expect(heading("es_ES") == "Jueves, 22 de octubre")
        #expect(heading("it_IT") == "Giovedì 22 ottobre")
        #expect(heading("pt_BR") == "Quinta-feira, 22 de outubro")
        #expect(heading("en_GB") == "Thursday 22 October")
        let sentence = Date.FormatStyle(locale: Locale(identifier: "es_ES"), timeZone: .gmt).month(.wide)
        #expect(day.formatted(sentence) == "octubre")
    }

    @Test("The camera, microphone and Face ID questions are translated", arguments: languages)
    func permissions(_ language: String) throws {
        let url = try #require(Self.bundle(language).url(forResource: "InfoPlist", withExtension: "strings"))
        let table = try #require(NSDictionary(contentsOf: url) as? [String: String])
        let asked = (Bundle.main.infoDictionary ?? [:]).keys.filter { $0.hasSuffix("UsageDescription") }
        #expect(asked.count == 6)
        for key in asked { #expect(table[key]?.isEmpty == false, "\(key) in \(language)") }
    }
}
