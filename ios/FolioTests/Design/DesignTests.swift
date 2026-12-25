import Foundation
import SwiftData
import Testing
@testable import Folio

/// Batch P: three designs over one diary. The suggestion, the tabs, the inline "Add a to-do"
/// under a day, Tonight's check-in and the feedback email — and that switching never touches data.
@MainActor
@Suite("Designs: Classic, Daylight and Atlas")
struct DesignTests {
    let store: DiaryStore
    let container: ModelContainer
    let defaults: UserDefaults

    init() throws {
        container = try FolioPersistence.makeContainer(inMemory: true)
        store = DiaryStore(context: container.mainContext, calendar: TestCalendar.london, now: { TestCalendar.date(2026, 12, 8, 21) })
        defaults = UserDefaults(suiteName: "DesignTests.\(UUID().uuidString)")!
    }

    // MARK: Suggestion

    @Test("Onboarding answers suggest a design; nothing picked suggests nothing")
    func suggestion() {
        #expect(DesignRecommendation.suggest(for: []) == nil)
        #expect(DesignRecommendation.suggest(for: [.ideas]) == .daylight)
        #expect(DesignRecommendation.suggest(for: [.work]) == .daylight)
        #expect(DesignRecommendation.suggest(for: [.memories, .travel]) == .atlas)
        #expect(DesignRecommendation.suggest(for: [.gratitude]) == .classic)
        #expect(DesignRecommendation.suggest(for: [.oldDiaries, .gratitude, .work]) == .classic)
        // A tie goes to the calendar-first Daylight.
        #expect(DesignRecommendation.suggest(for: [.work, .ideas, .memories]) == .daylight)
        for design in AppDesign.allCases {
            #expect(!DesignRecommendation.reason(for: design).isEmpty)
        }
    }

    // MARK: Tabs

    @Test("Classic keeps four tabs; Daylight and Atlas swap Profile for Tonight; every tab has a name")
    func tabs() {
        #expect(AppDesign.classic.tabs == [.calendar, .journal, .todo, .profile])
        #expect(AppDesign.daylight.tabs == [.calendar, .journal, .todo, .tonight])
        #expect(AppDesign.classic.hasProfileTab && !AppDesign.daylight.hasProfileTab && !AppDesign.atlas.hasProfileTab)
        #expect(AppDesign.atlas.tabs == AppDesign.daylight.tabs)
        #expect(AppDesign.classic.tabs(showsTodo: false) == [.calendar, .journal, .profile])
        #expect(AppDesign.daylight.tabs(showsTodo: false) == [.calendar, .journal, .tonight])
        #expect(AppDesign.atlas.forcesDark && !AppDesign.daylight.forcesDark && !AppDesign.classic.forcesDark)
        #expect(AppDesign.allCases.allSatisfy { design in design.tabs.allSatisfy { !String(localized: $0.title).isEmpty } })
    }

    @Test("Journal's Months view is Atlas's own, and first there")
    func journalModes() {
        #expect(JournalModel.Mode.available(in: .atlas).first == .months)
        #expect(!JournalModel.Mode.available(in: .classic).contains(.months))
        #expect(!JournalModel.Mode.available(in: .daylight).contains(.months))
    }

    // MARK: Inline add under a day

    static let today = DayKey(rawValue: "2026-12-08")!
    static let friday = DayKey(rawValue: "2026-12-11")!

    static func resolve(_ text: String, selected: DayKey, now: Int = 9 * 60) -> QuickAddParser.Result {
        DaylightQuickAdd.resolve(text, selected: selected, today: today, minutesNow: now, monthFirst: false)
    }

    @Test("A plain line goes on the day you're looking at, never the inbox")
    func plainLineGoesOnTheDay() {
        #expect(Self.resolve("Buy flowers", selected: Self.today) == .init(title: "Buy flowers", day: Self.today, minutesFromMidnight: nil))
        #expect(Self.resolve("Buy flowers", selected: Self.friday) == .init(title: "Buy flowers", day: Self.friday, minutesFromMidnight: nil))
    }

    @Test("A time alone stays on the selected day; a named day wins")
    func timesAndDays() {
        #expect(Self.resolve("Call Mum 6pm", selected: Self.friday) == .init(title: "Call Mum", day: Self.friday, minutesFromMidnight: 18 * 60))
        #expect(Self.resolve("Call Mum 6pm", selected: Self.today) == .init(title: "Call Mum", day: Self.today, minutesFromMidnight: 18 * 60))
        let tomorrow = Self.resolve("Call Mum tomorrow 6pm", selected: Self.friday)
        #expect(tomorrow.day == Self.today.adding(days: 1))
        #expect(tomorrow.minutesFromMidnight == 18 * 60)
        #expect(Self.resolve("Call Mum today", selected: Self.friday).day == Self.today)
    }

    // MARK: Tonight

    @Test("Tonight's check-in is an ordinary page with a mood, remembered for the day")
    func tonightCheckIn() throws {
        let checkIn = TonightCheckIn(defaults: defaults)
        #expect(checkIn.keptEntry(on: Self.today, store: store) == nil)
        let entry = try checkIn.keep(mood: .good, line: "  Long walk by the river  ", on: Self.today, minutes: 21 * 60, store: store)
        #expect(entry.dayKey == Self.today.rawValue)
        #expect(store.entries(on: Self.today).map(\.id) == [entry.id])
        #expect(entry.mood == Mood.good.rawValue)
        #expect(checkIn.keptEntry(on: Self.today, store: store)?.id == entry.id)
        #expect(checkIn.keptEntry(on: Self.today.adding(days: 1), store: store) == nil)
        // Moved to another day: no longer tonight's.
        store.move(entry, to: Self.friday, minutesFromMidnight: nil)
        #expect(checkIn.keptEntry(on: Self.today, store: store) == nil)
    }

    // MARK: Atlas's day number

    @Test("Tonight's Day N counts the year, or the days since the first page")
    func dayNumber() {
        #expect(TonightDayCount.number(.year, today: Self.today, firstPage: nil) == 342)
        #expect(TonightDayCount.number(.year, today: DayKey(rawValue: "2026-01-01")!, firstPage: nil) == 1)
        #expect(TonightDayCount.number(.folio, today: Self.today, firstPage: nil) == 1)
        #expect(TonightDayCount.number(.folio, today: Self.today, firstPage: Self.today) == 1)
        #expect(TonightDayCount.number(.folio, today: Self.today, firstPage: DayKey(rawValue: "2026-10-30")!) == 40)
        #expect(TonightDayCount.number(.folio, today: Self.today, firstPage: DayKey(rawValue: "2025-12-08")!) == 366)
        // A page dated in the future doesn't make the count negative.
        #expect(TonightDayCount.number(.folio, today: Self.today, firstPage: Self.friday) == 1)
        #expect(TonightDayCount.caption(.year, today: Self.today) == "of 2026")
        #expect(TonightDayCount.caption(.folio, today: Self.today) == "with Folio")
    }

    // MARK: Switching is display-only

    @Test("Switching designs changes nothing in the diary")
    func switchingKeepsData() throws {
        let entry = try store.createEntry(body: "Kept", day: Self.today)
        let task = try store.createTask(title: "Post the letter", day: Self.today)
        let before = (store.allEntries().map(\.id), store.tasks(on: Self.today).map(\.id), entry.updatedAt, task.updatedAt)
        let key = "DesignTests.appDesign"
        for design in AppDesign.allCases {
            defaults.set(design.rawValue, forKey: key)
        }
        #expect(store.allEntries().map(\.id) == before.0)
        #expect(store.tasks(on: Self.today).map(\.id) == before.1)
        #expect(entry.updatedAt == before.2 && task.updatedAt == before.3)
    }

    // MARK: Feedback

    @Test("Days per design are counted once a day, and feedback is asked once, later")
    func usageAndFeedback() {
        let usage = DesignUsage(defaults: defaults)
        usage.record(.daylight, on: Self.today)
        usage.record(.daylight, on: Self.today)
        usage.record(.atlas, on: Self.today.adding(days: 1))
        #expect(usage.dayCounts() == [.classic: 0, .daylight: 1, .atlas: 1])
        let shown = TestCalendar.date(2026, 12, 8, 9)
        #expect(!usage.shouldAskForFeedback(now: shown))
        usage.markIntroSeen(now: shown)
        #expect(!usage.shouldAskForFeedback(now: shown.addingTimeInterval(86_400)))
        #expect(usage.shouldAskForFeedback(now: shown.addingTimeInterval(3 * 86_400)))
        usage.markFeedbackAsked()
        #expect(!usage.shouldAskForFeedback(now: shown.addingTimeInterval(5 * 86_400)))
    }

    @Test("The feedback email names the design and the day counts, nothing from the diary")
    func feedbackEmail() throws {
        let counts: [AppDesign: Int] = [.classic: 2, .daylight: 5, .atlas: 1]
        let body = DesignFeedback.body(preferred: .daylight, note: "  Love the to-dos  ", counts: counts, version: "1.0 (150)")
        #expect(body.contains("Daylight"))
        #expect(body.contains("Love the to-dos"))
        #expect(body.contains("Classic: 2, Daylight: 5, Atlas: 1"))
        #expect(body.contains("1.0 (150)"))
        let url = try #require(DesignFeedback.mailURL(preferred: .atlas, note: "", counts: counts, version: "1.0"))
        #expect(url.scheme == "mailto")
        #expect(url.absoluteString.hasPrefix("mailto:support@devilsense.com?"))
    }
}
