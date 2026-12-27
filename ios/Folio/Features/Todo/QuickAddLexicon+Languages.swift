import Foundation

nonisolated extension QuickAddLexicon {
    // Shared shapes: 5/11, 5-11-2026, 5.11.2026 (dots only with a year, so "5.30" stays a time).
    private static let slashDate = "(?<first>\\d{1,2})[/-](?<second>\\d{1,2})(?:[/-](?<year>\\d{4}|\\d{2}))?"
    private static let dotDate = "(?<first>\\d{1,2})\\.(?<second>\\d{1,2})\\.(?<year>\\d{4}|\\d{2})"
    private static let clock = "(?<hour>\\d{1,2})(?:[:.](?<minute>\\d{2}))?"
    private static let clockWithMinutes = "(?<hour>\\d{1,2})[:.](?<minute>\\d{2})"

    static let english: QuickAddLexicon = {
        let weekday = "(?<weekday>mon(?:day)?|tue(?:s(?:day)?)?|wed(?:nesday)?|thu(?:r(?:s(?:day)?)?)?|fri(?:day)?|sat(?:urday)?|sun(?:day)?)"
        let month = "(?<month>jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)"
        return QuickAddLexicon(
            days: patterns([
                (.dayAfterTomorrow, "day after tomorrow"),
                (.today, "today"),
                (.tonight, "tonight"),
                (.tomorrow, "tomorrow|tmrw|tmr"),
                (.relative, "(?:in|after) (?<count>\\d{1,3}|a|an|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve) (?<unit>days?|weeks?|months?)"),
                (.nextWeekOrMonth, "next (?<unit>week|month)"),
                (.weekend, "(?:this )?weekend"),
                // Full names on their own; short ones ("sun", "wed") only after on/this/next.
                (.weekday, "(?:on )?(?:(?:(?<next>next)|this) )?(?<weekday>monday|tuesday|wednesday|thursday|friday|saturday|sunday)"),
                (.weekday, "(?:on |(?:(?<next>next)|this) )\(weekday)"),
                (.date, "(?:on )?(?:the )?(?<day>\\d{1,2})(?:st|nd|rd|th)?(?: of)? \(month),?(?: (?<year>\\d{4}))?"),
                (.date, "(?:on )?\(month) (?<day>\\d{1,2})(?:st|nd|rd|th)?,?(?: (?<year>\\d{4}))?"),
                (.numeric, "(?:on )?\(slashDate)"),
                (.numeric, "(?:on )?\(dotDate)"),
            ]),
            times: patterns([
                (.halfDayClock, "(?:at )?\(clock) ?(?<half>am|pm|a\\.m\\.|p\\.m\\.)"),
                (.openClock, "(?:at )?\(clockWithMinutes)"),
                (.openClock, "at (?<hour>\\d{1,2})"),
                (.partOfDay, "(?:at |in the |this )?(?<part>noon|midday|morning|afternoon|evening)"),
            ]),
            weekdays: ["sun", "mon", "tue", "wed", "thu", "fri", "sat"],
            months: ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"],
            numbers: ["a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7,
                      "eight": 8, "nine": 9, "ten": 10, "eleven": 11, "twelve": 12],
            week: ["week"], month: ["month"],
            partsOfDay: [("afternoon", 900), ("noon", 720), ("midday", 720), ("morning", 540), ("evening", 1080)],
            afternoon: ["p"])
    }()

    static let german: QuickAddLexicon = {
        let month = "(?<month>januar|jänner|jan|februar|feb|märz|mär|april|apr|mai|juni|jun|juli|jul|august|aug|september|sept|sep|oktober|okt|november|nov|dezember|dez)\\.?"
        let count = "(?<count>\\d{1,3}|einem|einer|zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf)"
        return QuickAddLexicon(
            days: patterns([
                (.dayAfterTomorrow, "übermorgen|uebermorgen"),
                (.tonight, "heute (?:abend|nacht)"),
                (.today, "heute"),
                (.tomorrow, "morgen"),
                (.relative, "in \(count) (?<unit>tag(?:en)?|wochen?|monat(?:en)?)"),
                (.nextWeekOrMonth, "(?:nächste[nr]?|kommende[nr]?) (?<unit>woche|monat)"),
                (.weekend, "(?:am |dieses )?wochenende"),
                (.weekday, "(?:am |(?:(?<next>nächste[nr]?|kommende[nr]?)|diese[nr]?) )?(?<weekday>montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonnabend|sonntag)"),
                (.weekday, "am (?<weekday>mo|di|mi|do|fr|sa|so)"),
                (.date, "(?:am )?(?<day>\\d{1,2})\\.? \(month)(?: (?<year>\\d{4}))?"),
                (.numeric, "(?:am )?\(slashDate)"),
                (.numeric, "(?:am )?(?<first>\\d{1,2})\\.(?<second>\\d{1,2})\\.(?<year>\\d{4}|\\d{2})?"),
            ]),
            times: patterns([
                (.exactClock, "(?:um )?\(clock) ?(?:uhr|h)"),
                (.exactClock, "(?:um )?(?<hour>\\d{1,2}) uhr (?<minute>\\d{2})"),
                (.openClock, "(?:um |gegen )?(?<hour>\\d{1,2}):(?<minute>\\d{2})"),
                (.openClock, "um \(clock)"),
                (.partOfDay, "(?:am |heute )?(?<part>mittags?|vormittags?|nachmittags?|abends?|früh)|(?<part2>morgens|am morgen)"),
            ]),
            weekdays: ["so", "mo", "di", "mi", "do", "fr", "sa"],
            months: ["jan", "feb", "mar", "apr", "mai", "jun", "jul", "aug", "sep", "okt", "nov", "dez"],
            numbers: ["einem": 1, "einer": 1, "zwei": 2, "drei": 3, "vier": 4, "funf": 5, "sechs": 6, "sieben": 7,
                      "acht": 8, "neun": 9, "zehn": 10, "elf": 11, "zwolf": 12],
            week: ["woche"], month: ["monat"],
            partsOfDay: [("nachmittag", 900), ("vormittag", 600), ("mittag", 720), ("abend", 1200), ("fruh", 540), ("morgen", 540)],
            afternoon: [])
    }()

    static let spanish: QuickAddLexicon = {
        let month = "(?<month>enero|ene|febrero|feb|marzo|mar|abril|abr|mayo|may|junio|jun|julio|jul|agosto|ago|septiembre|setiembre|sept|sep|octubre|oct|noviembre|nov|diciembre|dic)\\.?"
        let count = "(?<count>\\d{1,3}|una?|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce)"
        let half = "(?<half>a\\. ?m\\.|p\\. ?m\\.|am|pm|de la mañana|de la tarde|de la noche)"
        return QuickAddLexicon(
            days: patterns([
                (.dayAfterTomorrow, "pasado mañana"),
                (.tonight, "(?:hoy por la|esta) noche"),
                (.today, "hoy"),
                (.tomorrow, "mañana"),
                (.relative, "(?:en|dentro de) \(count) (?<unit>días?|semanas?|mes(?:es)?)"),
                (.nextWeekOrMonth, "(?:la |el )?próxim[oa] (?<unit>semana|mes)|(?:la |el )?(?<unit2>semana|mes) que viene"),
                (.weekend, "(?:el |este )?(?:fin de semana|finde)"),
                (.weekday, "(?:el |este )?(?:(?<next>próximo) )?(?<weekday>lunes|martes|miércoles|jueves|viernes|sábado|domingo)(?<next2> que viene)?"),
                (.date, "(?:el )?(?<day>\\d{1,2}) (?:de )?\(month)(?: (?:de |del )?(?<year>\\d{4}))?"),
                (.numeric, "(?:el )?\(slashDate)"),
                (.numeric, "(?:el )?\(dotDate)"),
            ]),
            times: patterns([
                (.halfDayClock, "(?:a las? )?\(clock) ?\(half)"),
                (.exactClock, "(?:a las? )?\(clock) ?h"),
                (.openClock, "(?:a las? )?\(clockWithMinutes)"),
                (.openClock, "a las? (?<hour>\\d{1,2})"),
                (.partOfDay, "(?:al )?(?<part>mediodía)|(?:por|en|a) la (?<part2>mañana|tarde|noche)"),
            ]),
            weekdays: ["dom", "lun", "mar", "mie", "jue", "vie", "sab"],
            months: ["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "se", "oct", "nov", "dic"],
            numbers: ["un": 1, "una": 1, "dos": 2, "tres": 3, "cuatro": 4, "cinco": 5, "seis": 6, "siete": 7,
                      "ocho": 8, "nueve": 9, "diez": 10, "once": 11, "doce": 12],
            week: ["semana"], month: ["mes"],
            partsOfDay: [("mediodia", 720), ("manana", 540), ("tarde", 960), ("noche", 1200)],
            afternoon: ["p", "de la tarde", "de la noche"])
    }()

    static let italian: QuickAddLexicon = {
        let month = "(?<month>gennaio|gen|febbraio|feb|marzo|mar|aprile|apr|maggio|mag|giugno|giu|luglio|lug|agosto|ago|settembre|sett|set|ottobre|ott|novembre|nov|dicembre|dic)\\.?"
        let count = "(?<count>\\d{1,3}|una?|due|tre|quattro|cinque|sei|sette|otto|nove|dieci|undici|dodici)"
        let half = "(?<half>di mattina|del mattino|del pomeriggio|di sera|am|pm)"
        return QuickAddLexicon(
            days: patterns([
                (.dayAfterTomorrow, "dopodomani|dopo domani"),
                (.tonight, "stasera|questa sera"),
                (.today, "oggi"),
                (.tomorrow, "domani"),
                (.relative, "(?:tra|fra) \(count) (?<unit>giorn[oi]|settiman[ae]|mes[ei])"),
                (.nextWeekOrMonth, "(?:la |il )?prossim[oa] (?<unit>settimana|mese)|(?:la |il )?(?<unit2>settimana|mese) prossim[oa]"),
                (.weekend, "(?:questo |nel |il )?(?:weekend|week-end|fine settimana)"),
                (.weekday, "(?:questo |questa )?(?:(?<next>(?:il |la )?prossim[oa]) )?(?<weekday>lunedì|martedì|mercoledì|giovedì|venerdì|sabato|domenica)(?<next2> prossim[oa])?"),
                (.date, "(?:il |l')?(?<day>\\d{1,2})°? \(month)(?: (?<year>\\d{4}))?"),
                (.numeric, "(?:il )?\(slashDate)"),
                (.numeric, "(?:il )?\(dotDate)"),
            ]),
            times: patterns([
                (.halfDayClock, "(?:alle |all'|ore )?\(clock) ?\(half)"),
                (.openClock, "(?:alle |all'|alle ore |ore )?\(clockWithMinutes)"),
                (.openClock, "(?:alle |all'|alle ore |ore )(?<hour>\\d{1,2})"),
                (.partOfDay, "(?:a )?(?<part>mezzogiorno)|(?:di |nel |questo |questa |la )?(?<part2>stamattina|mattina|pomeriggio|sera)"),
            ]),
            weekdays: ["dom", "lun", "mar", "mer", "gio", "ven", "sab"],
            months: ["gen", "feb", "mar", "apr", "mag", "giu", "lug", "ago", "set", "ott", "nov", "dic"],
            numbers: ["un": 1, "una": 1, "due": 2, "tre": 3, "quattro": 4, "cinque": 5, "sei": 6, "sette": 7,
                      "otto": 8, "nove": 9, "dieci": 10, "undici": 11, "dodici": 12],
            week: ["settiman"], month: ["mes"],
            partsOfDay: [("mezzogiorno", 720), ("mattina", 540), ("pomeriggio", 900), ("sera", 1200)],
            afternoon: ["p", "del pomeriggio", "di sera"])
    }()

    static let portuguese: QuickAddLexicon = {
        let month = "(?<month>janeiro|jan|fevereiro|fev|março|mar|abril|abr|maio|mai|junho|jun|julho|jul|agosto|ago|setembro|set|outubro|out|novembro|nov|dezembro|dez)\\.?"
        let count = "(?<count>\\d{1,3}|uma?|dois|duas|três|quatro|cinco|seis|sete|oito|nove|dez|onze|doze)"
        let half = "(?<half>da manhã|da tarde|da noite|am|pm)"
        return QuickAddLexicon(
            days: patterns([
                (.dayAfterTomorrow, "depois de amanhã"),
                (.tonight, "hoje (?:à|de) noite|esta noite"),
                (.today, "hoje"),
                (.tomorrow, "amanhã"),
                (.relative, "(?:em|daqui a) \(count) (?<unit>dias?|semanas?|mês|meses)"),
                (.nextWeekOrMonth, "(?:na |no |a |o )?próxim[oa] (?<unit>semana|mês)|(?:na |no |a |o )?(?<unit2>semana|mês) que vem"),
                (.weekend, "(?:no |neste |este )?(?:fim de semana|fds)"),
                // "segunda" and "quinta" are also "second" and "fifth": alone they need -feira.
                (.weekday, "(?:na |no |nesta |neste )?(?:(?<next>próxim[oa]) )?(?<weekday>(?:segunda|terça|quarta|quinta|sexta)-feira|sábado|domingo)(?<next2> que vem)?"),
                (.weekday, "(?:na |nesta |(?<next>(?:na )?próxima) )(?<weekday>segunda|terça|quarta|quinta|sexta)(?<next2> que vem)?"),
                (.date, "(?:no |em )?(?:dia )?(?<day>\\d{1,2})º? (?:de )?\(month)(?: (?:de )?(?<year>\\d{4}))?"),
                (.numeric, "(?:no |em )?(?:dia )?\(slashDate)"),
                (.numeric, "(?:no |em )?(?:dia )?\(dotDate)"),
            ]),
            times: patterns([
                (.halfDayClock, "(?:às |à )?\(clock)h? ?\(half)"),
                (.exactClock, "(?:às |à )?(?<hour>\\d{1,2}) ?h(?:oras?)?(?<minute>\\d{2})?"),
                (.openClock, "(?:às |à )?\(clockWithMinutes)"),
                (.openClock, "(?:às|à) (?<hour>\\d{1,2})"),
                (.partOfDay, "(?:ao )?(?<part>meio-dia|meio dia)|(?:de|pela|à) (?<part2>manhã|tarde|noite)"),
            ]),
            weekdays: ["dom", "seg", "ter", "qua", "qui", "sex", "sab"],
            months: ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"],
            numbers: ["um": 1, "uma": 1, "dois": 2, "duas": 2, "tres": 3, "quatro": 4, "cinco": 5, "seis": 6, "sete": 7,
                      "oito": 8, "nove": 9, "dez": 10, "onze": 11, "doze": 12],
            week: ["semana"], month: ["mes"],
            partsOfDay: [("meio", 720), ("manha", 540), ("tarde", 900), ("noite", 1200)],
            afternoon: ["p", "da tarde", "da noite"])
    }()

    /// Japanese puts no spaces between words, so what follows a phrase decides: "今日の18時" is a
    /// time today, "今日のニュース" stays a title; "日曜" is Sunday, "日曜大工" isn't.
    static let japanese: QuickAddLexicon = {
        let after = "(?:の(?=[0-9０-９午正])|(?!の)(?:に|は|、)?)"
        let shortDay = "[月火水木金土日]曜(?=[にの、\\s0-9０-９]|$)"
        return QuickAddLexicon(
            days: patterns([
                (.dayAfterTomorrow, "(?:明後日|あさって)\(after)"),
                (.tonight, "(?:今夜|今晩)\(after)"),
                (.today, "(?:今日|本日)\(after)"),
                (.tomorrow, "(?:明日|あした)\(after)"),
                (.relative, "(?<count>\\d{1,3})(?<unit>日|週間|[かヶカヵケ]月)後\(after)"),
                (.weekday, "(?<nextWeek>来週)の?(?<weekday>[月火水木金土日]曜日|\(shortDay))\(after)"),
                (.weekday, "(?:(?:(?<next>次|今度)|今週)の)?(?<weekday>[月火水木金土日]曜日|\(shortDay))\(after)"),
                (.nextWeekOrMonth, "(?<unit>来週|来月)\(after)"),
                (.weekend, "(?:今週末|週末)\(after)"),
                (.date, "(?:(?<year>\\d{4})年)?(?<month>\\d{1,2})月(?<day>\\d{1,2})日\(after)"),
                (.numeric, "\(slashDate)(?![0-9０-９])\(after)"),
            ], spaced: false),
            times: patterns([
                (.halfDayClock, "(?<half>午前|午後|朝|夕方|夜)(?<hour>\\d{1,2})時(?:(?<minute>\\d{1,2})分|(?<halfPast>半))?(?!間)(?:に|から|、)?"),
                (.exactClock, "(?<hour>\\d{1,2})時(?:(?<minute>\\d{1,2})分|(?<halfPast>半))?(?!間)(?:に|から|、)?"),
                (.openClock, "(?<hour>\\d{1,2})[:：](?<minute>\\d{2})(?:に|から|、)?"),
                (.partOfDay, "(?<part>正午)(?:に|、)?|(?<part2>朝|昼|夕方|夜)(?:に|、|(?=\\s))"),
            ], spaced: false),
            weekdays: ["日", "月", "火", "水", "木", "金", "土"],
            months: [], numbers: [:],
            week: ["週", "来週"], month: ["か月", "ヶ月", "カ月", "ヵ月", "ケ月", "来月"],
            partsOfDay: [("正午", 720), ("朝", 540), ("昼", 720), ("夕方", 1080), ("夜", 1200)],
            afternoon: ["午後", "夕方", "夜"], monthFirst: true)
    }()
}
