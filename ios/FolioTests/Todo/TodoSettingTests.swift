import Foundation
import SwiftData
import Testing
@testable import Folio

/// Turning To-do off hides every task and deletes none (owner request, December 2026).
@MainActor
@Suite("To-do on or off")
struct TodoSettingTests {
    let container: ModelContainer
    let store: DiaryStore
    let defaults: UserDefaults

    init() throws {
        container = try FolioPersistence.makeContainer(inMemory: true)
        store = DiaryStore(context: container.mainContext, calendar: TestCalendar.london, now: { TestCalendar.date(2026, 12, 25, 9) })
        defaults = try #require(UserDefaults(suiteName: "TodoSettingTests.\(UUID().uuidString)"))
        store.preferences = defaults
    }

    @Test("On until someone turns it off")
    func defaultsToOn() {
        #expect(store.showsTodo)
    }

    @Test("Off hides tasks on days, marks, the greeting, search and widgets; on brings every one back")
    func hidesWithoutDeleting() async throws {
        let today = store.today
        try store.createEntry(title: "Garden day", body: "", day: today)
        let open = try store.createTask(title: "Water the garden", day: today)
        let done = try store.createTask(title: "Garden shears", day: today)
        store.setCompleted(done, true)
        try store.addSubtask(title: "Fill the can", to: open)
        let saved = store.allTasks(includingSubtasks: true).map(\.id)
        let changed = open.updatedAt

        func seen() async -> (day: Int, marks: Int, greeting: Int, search: Int, widget: Int) {
            let marker = store.markers(for: today.monthKey, firstWeekday: 2)[today]
            let index = await SearchIndexer().build(container: container, includesTasks: store.showsTodo)
            return (store.tasks(on: today).count, (marker?.openTaskCount ?? 0) + (marker?.doneTaskCount ?? 0),
                    store.greetingSummary().tasksToday, index.search(SearchQuery(text: "garden")).count,
                    WidgetSnapshotWriter.makeSnapshot(store: store).tasks.count)
        }

        #expect(await seen() == (2, 2, 1, 3, 2))

        defaults.set(false, forKey: TodoSetting.key)
        store.commit() // what the switch does, through `lookChanged()`
        #expect(await seen() == (0, 0, 0, 1, 0))
        #expect(store.entries(on: today).count == 1, "pages stay")
        #expect(WidgetSnapshotWriter.makeSnapshot(store: store).showsTodo == false)
        #expect(store.allTasks(includingSubtasks: true).map(\.id) == saved, "every task is still saved")
        #expect(open.updatedAt == changed && store.trashedTasks().isEmpty, "none was touched")

        defaults.set(true, forKey: TodoSetting.key)
        store.commit()
        #expect(await seen() == (2, 2, 1, 3, 2))
    }
}
