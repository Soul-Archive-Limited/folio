import SwiftUI

@main
struct FolioApp: App {
    @State private var launcher: DiaryLauncher
    @State private var search = SearchCenter()
    @State private var calendarEvents = CalendarEvents()

    init() {
        // Before anything draws: two crashes in a row put the look settings back (DECISIONS 342).
        CrashLoopGuard.appLaunched()
        TourModel.configure()
        let launcher = DiaryLauncher()
        _launcher = State(initialValue: launcher)
        // Siri and Shortcuts run in this process (Batch J): they reach the diary through here.
        AppServices.openStore = { launcher.open()?.store }
    }

    var body: some Scene {
        WindowGroup {
            DiaryRoot(launcher: launcher)
                .environment(search)
                .environment(calendarEvents)
        }
        .commands { FolioCommands() }
        .backgroundTask(.appRefresh(TrashMaintenance.refreshTaskID)) { [launcher] in
            await launcher.backgroundRefresh()
        }
    }
}
