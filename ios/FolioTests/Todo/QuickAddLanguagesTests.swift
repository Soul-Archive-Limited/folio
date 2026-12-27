import Foundation
import Testing
@testable import Folio

/// Tuesday 27 October 2026, 09:30, in every language Folio speaks besides English.
@Suite("Quick add understands dates and times in every language")
nonisolated struct QuickAddLanguagesTests {
    struct Case: CustomTestStringConvertible, Sendable {
        let language: String
        let text: String
        let title: String
        let day: String?
        let time: String?
        var testDescription: String { "\(language): \"\(text)\"" }

        init(_ language: String, _ text: String, _ title: String, _ day: String?, _ time: String? = nil) {
            (self.language, self.text, self.title, self.day, self.time) = (language, text, title, day, time)
        }
    }

    static let german: [Case] = [
        Case("de", "Leo anrufen 18 Uhr", "Leo anrufen", "2026-10-27", "18:00"),
        Case("de", "Leo anrufen morgen um 18:30", "Leo anrufen", "2026-10-28", "18:30"),
        Case("de", "Leo anrufen morgen 6 Uhr", "Leo anrufen", "2026-10-28", "06:00"),
        Case("de", "Laufen morgen früh", "Laufen", "2026-10-28", "09:00"),
        Case("de", "Kino heute Abend", "Kino", "2026-10-27", "20:00"),
        Case("de", "Zahnarzt übermorgen", "Zahnarzt", "2026-10-29"),
        Case("de", "Zahnarzt in zwei Wochen", "Zahnarzt", "2026-11-10"),
        Case("de", "Miete nächsten Monat", "Miete", "2026-11-27"),
        Case("de", "Sport am Freitag", "Sport", "2026-10-30"),
        Case("de", "Sport nächsten Dienstag", "Sport", "2026-11-03"),
        Case("de", "Wandern am Wochenende", "Wandern", "2026-10-31"),
        Case("de", "Geschenk am 12. Dezember", "Geschenk", "2026-12-12"),
        Case("de", "Geschenk 5.11.", "Geschenk", "2026-11-05"),
        Case("de", "Geschenk 05.11.2026", "Geschenk", "2026-11-05"),
        Case("de", "Heute-Show ansehen", "Heute-Show ansehen", nil),
        Case("de", "Brot kaufen", "Brot kaufen", nil),
    ]

    static let spanish: [Case] = [
        Case("es", "Llamar a Leo a las 18:00", "Llamar a Leo", "2026-10-27", "18:00"),
        Case("es", "Llamar a Leo mañana a las 6 de la tarde", "Llamar a Leo", "2026-10-28", "18:00"),
        Case("es", "Llamar a Leo manana 6 pm", "Llamar a Leo", "2026-10-28", "18:00"),
        Case("es", "Correr mañana por la mañana", "Correr", "2026-10-28", "09:00"),
        Case("es", "Cine esta noche", "Cine", "2026-10-27", "20:00"),
        Case("es", "Dentista pasado mañana", "Dentista", "2026-10-29"),
        Case("es", "Dentista en 3 días", "Dentista", "2026-10-30"),
        Case("es", "Alquiler el mes que viene", "Alquiler", "2026-11-27"),
        Case("es", "Gimnasio el viernes", "Gimnasio", "2026-10-30"),
        Case("es", "Gimnasio el próximo martes", "Gimnasio", "2026-11-03"),
        Case("es", "Regalo 12 de diciembre", "Regalo", "2026-12-12"),
        Case("es", "Regalo 5/11", "Regalo", "2026-11-05"),
        Case("es", "Comprar pan", "Comprar pan", nil),
    ]

    static let italian: [Case] = [
        Case("it", "Chiamare Leo alle 18", "Chiamare Leo", "2026-10-27", "18:00"),
        Case("it", "Chiamare Leo domani alle 18.30", "Chiamare Leo", "2026-10-28", "18:30"),
        Case("it", "Correre domani mattina", "Correre", "2026-10-28", "09:00"),
        Case("it", "Cinema stasera", "Cinema", "2026-10-27", "20:00"),
        Case("it", "Dentista dopodomani", "Dentista", "2026-10-29"),
        Case("it", "Dentista tra due settimane", "Dentista", "2026-11-10"),
        Case("it", "Palestra venerdi", "Palestra", "2026-10-30"),
        Case("it", "Palestra martedì prossimo", "Palestra", "2026-11-03"),
        Case("it", "Regalo il 12 dicembre", "Regalo", "2026-12-12"),
        Case("it", "Gita nel weekend", "Gita", "2026-10-31"),
        Case("it", "Comprare il pane", "Comprare il pane", nil),
    ]

    static let portuguese: [Case] = [
        Case("pt-BR", "Ligar para o Leo às 18h", "Ligar para o Leo", "2026-10-27", "18:00"),
        Case("pt-BR", "Ligar para o Leo amanhã 18h30", "Ligar para o Leo", "2026-10-28", "18:30"),
        Case("pt-BR", "Correr amanha de manhã", "Correr", "2026-10-28", "09:00"),
        Case("pt-BR", "Cinema hoje à noite", "Cinema", "2026-10-27", "20:00"),
        Case("pt-BR", "Dentista depois de amanhã", "Dentista", "2026-10-29"),
        Case("pt-BR", "Dentista daqui a 2 semanas", "Dentista", "2026-11-10"),
        Case("pt-BR", "Academia na sexta", "Academia", "2026-10-30"),
        Case("pt-BR", "Academia sexta-feira", "Academia", "2026-10-30"),
        Case("pt-BR", "Presente 12 de dezembro", "Presente", "2026-12-12"),
        Case("pt-BR", "Aluguel mês que vem", "Aluguel", "2026-11-27"),
        Case("pt-BR", "Ler a quinta", "Ler a quinta", nil),
    ]

    static let japanese: [Case] = [
        Case("ja", "18時にレオに電話", "レオに電話", "2026-10-27", "18:00"),
        Case("ja", "レオに電話 18時", "レオに電話", "2026-10-27", "18:00"),
        Case("ja", "明日18時にレオに電話", "レオに電話", "2026-10-28", "18:00"),
        Case("ja", "明日の午後6時半にレオに電話", "レオに電話", "2026-10-28", "18:30"),
        Case("ja", "レオに電話 明日 18:30", "レオに電話", "2026-10-28", "18:30"),
        Case("ja", "今夜映画を見る", "映画を見る", "2026-10-27", "20:00"),
        Case("ja", "明後日歯医者", "歯医者", "2026-10-29"),
        Case("ja", "３日後に歯医者", "歯医者", "2026-10-30"),
        Case("ja", "金曜日にジム", "ジム", "2026-10-30"),
        Case("ja", "来週の金曜日にジム", "ジム", "2026-11-06"),
        Case("ja", "来週ジム", "ジム", "2026-11-03"),
        Case("ja", "12月12日にプレゼントを買う", "プレゼントを買う", "2026-12-12"),
        Case("ja", "プレゼントを買う 11/5", "プレゼントを買う", "2026-11-05"),
        Case("ja", "今日のニュースを読む", "今日のニュースを読む", nil),
        Case("ja", "日曜大工", "日曜大工", nil),
        Case("ja", "朝ごはんを作る", "朝ごはんを作る", nil),
        Case("ja", "3時間歩く", "3時間歩く", nil),
    ]

    @Test(arguments: german + spanish + italian + portuguese + japanese)
    func reads(_ sample: Case) {
        let result = QuickAddParser.parse(sample.text, today: QuickAddNaturalTests.today, minutesNow: QuickAddNaturalTests.now,
                                          monthFirst: false, lexicon: .lexicon(for: sample.language))
        #expect(result.title == sample.title)
        #expect(result.day?.rawValue == sample.day)
        #expect(QuickAddNaturalTests.hhmm(result.minutesFromMidnight) == sample.time)
    }

    @Test("Every pattern in every language compiles", arguments: ["en", "de", "es", "it", "pt-BR", "ja"])
    func compiles(_ language: String) {
        let lexicon = QuickAddLexicon.lexicon(for: language)
        #expect(lexicon.days.count >= 10)
        #expect(lexicon.times.count >= 4)
    }
}
