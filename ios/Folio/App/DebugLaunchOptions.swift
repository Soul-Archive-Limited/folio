#if DEBUG
import Foundation

/// DEBUG-only launch arguments for screenshots and UI checks. `UserDefaults` reads
/// `-key value` pairs from the launch arguments automatically.
///
/// - `-FolioScreen gallery|cover|greeting` opens one screen directly.
/// - `-FolioNow 2026-10-26T08:15` fakes the clock (local time).
/// - `-FolioGreetingHold YES` stops the greeting before it dissolves.
/// - `-displayName Sam` sets the name in the synced settings.
/// - `-FolioAvatar folio:07` sets the profile picture to a Folio avatar.
/// - `-FolioSeedPhotoEntry 10` adds today's entry "Ten photos" with that many photos.
/// - `-FolioSeedLongEntry YES` adds today's "Very long entry" (~50,000 characters).
/// - `-FolioResetData YES` erases the local store first.
/// - `-FolioSampleData YES` loads sample data into an empty store; with `-FolioSampleMonth YES`,
///   one month with a photo on almost every day (the App Store pictures).
/// - `-FolioForeignDiary YES` marks this iPhone's pages as another account's (Batch O).
/// - `-FolioStressData YES` loads 10,000 entries for performance checks.
/// - `-FolioSeedPixels YES` adds short pages with moods across this year (Year in Pixels shots).
/// - `-FolioHitchLog YES` counts late frames into `Documents/hitches.log` (Phase 13 audit).
/// - `-FolioSelectDay 2026-10-25` selects a day on the calendar.
/// - `-FolioFilter Travel` turns on the category filter for that category name.
/// - `-FolioJumpSheet YES` opens the Jump sheet.
/// - `-FolioCollapsed YES` collapses the calendar to the selected week.
/// - `-FolioSkipGreeting YES` skips the launch greeting (UI tests).
/// - `-FolioSeedTask "Title"` adds one task for today (UI tests).
/// - `-FolioSeedEntry "Title"` adds one entry for today (UI tests).
/// - `-FolioTab calendar|journal|todo|tonight|profile` opens a tab (Tonight: Daylight and Atlas).
/// - `-FolioDesign classic|daylight|atlas` starts in that design and stays switchable (Batch P).
///   Don't pass `-appDesign`: a launch argument outranks what the app saves, so the picker
///   could never change it. `-FolioDesignIntro YES`
///   lets the one-time "two new looks" sheet show (it never shows in DEBUG otherwise).
/// - `-FolioJournalMode photos` opens the Journal's Photos view.
/// - `-FolioTodoFilter Family` filters the To-do list by a category name.
/// - `-FolioOpen composer|composerLarge|taskComposer|entry|categories|categoryEdit` opens a screen
///   (composerLarge and entry use the selected day's first entry; categoryEdit edits the first category).
/// - `-FolioDesignGuide YES` lets the once-per-design guide show even with `-FolioNoTour YES`.
/// - `-FolioTourStep N` starts the tour at step N (1–6); `-FolioNoTour YES` keeps it away.
/// - `-FolioOnboardingPage N` opens onboarding at step N (0 welcome … 6 sync; 3 is the design step) when it shows.
/// - `-FolioDemo dictation|intelligence` scripted dictation / canned ✦ results (screenshots).
/// - `-FolioOpenTool mic|titles|polish|tasks` opens that tool in the composer.
/// - `-FolioFakeIntelligenceUnavailable YES` pretends Apple's model is unavailable.
/// - `-FolioToastSeconds 15` keeps toasts up longer (UI tests on slow CI).
/// - `-FolioTrashSamples YES` puts a few sample items in Recently Deleted.
/// - `-FolioOpen recentlyDeleted` (with `-FolioTab profile`) opens Recently Deleted.
/// - `-FolioProfilePage account|categories|appearance|writing|notifications|widgets|privacy|data|help`
///   (with `-FolioTab profile`) opens that Profile page (Batch N); `-FolioOpen editProfile` the
///   Edit profile sheet; `-FolioProfileSearch "lock"` types into Profile's search field.
/// - `-FolioJournalMode places` opens the Journal's Places map (Batch N).
/// - `-FolioResetAccount YES` signs this Simulator out and forgets every Folio Keychain item
///   (session, Data Keys, recovery keys) — a "new device" for the sync tests.
/// - `-FolioSkipOwnerAuth YES` skips the Face ID / passcode check before showing the recovery
///   key or approving a link (the Simulator's passcode sheet can't be driven by UI tests).
/// - `-FolioHoldLock YES` (with `-lockEnabled YES`) keeps the lock screen up without asking (screenshots).
/// - `-FolioAPIBase http://127.0.0.1:9/api/` points the API somewhere unreachable (offline tests).
/// - `-FolioRenameEntry "Old=>New"`, `-FolioTrashEntry Title`, `-FolioRestoreEntry Title` edit
///   an entry by title at launch, as local edits that sync (two-Simulator tests).
/// - `-FolioOpen scan -FolioScanSample /path/page.jpg` reads a sample page into the scan review.
/// - `-FolioSearch "river"` opens search on the launch tab with that text (Batch J).
enum DebugLaunchOptions {
    enum Screen: String {
        case gallery, cover, greeting
    }

    static var screen: Screen? {
        UserDefaults.standard.string(forKey: "FolioScreen").flatMap(Screen.init(rawValue:))
    }

    static var skipsGreeting: Bool {
        UserDefaults.standard.bool(forKey: "FolioSkipGreeting")
    }

    static var searchText: String? {
        UserDefaults.standard.string(forKey: "FolioSearch")
    }

    static var holdsGreeting: Bool {
        UserDefaults.standard.bool(forKey: "FolioGreetingHold")
    }

    @MainActor
    static func apply(to store: DiaryStore) {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "FolioResetAccount") {
            Keychain.deleteEverything()
            for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("sync.") { defaults.removeObject(forKey: key) }
        }
        if defaults.bool(forKey: "FolioResetData") {
            store.eraseAll()
            LocalDiaryOrigin.accountID = nil
            // Batch P: back to Classic with no design history, unless `-FolioDesign` says otherwise.
            for key in DesignUsage.allKeys + [AppDesign.key, TonightCheckIn.keptKey, TonightDayCount.key, "atlasTipDismissed", DesignGuideModel.seenKey,
                        ThemeStore.choiceKey, ThemeStore.customKey, JournalModel.foldKey, TodoModel.foldKey,
                        PreferenceKeys.todoCompletedExpanded] {
                defaults.removeObject(forKey: key)
            }
        }
        // Written to the app's own defaults (not read from the argument), so tapping another
        // design in the picker still works.
        if let raw = defaults.string(forKey: "FolioDesign"), AppDesign(rawValue: raw) != nil {
            defaults.set(raw, forKey: AppDesign.key)
        }
        if defaults.bool(forKey: "FolioSampleData") { PreviewData.loadIfEmpty(into: store) }
        // Batch O: pretend the pages on this iPhone came from another account (UI test).
        if defaults.bool(forKey: "FolioForeignDiary") { LocalDiaryOrigin.accountID = UUID() }
        if defaults.bool(forKey: "FolioStressData"), store.isEmpty { PreviewData.loadStressData(into: store) }
        if defaults.bool(forKey: "FolioSeedPixels") { PreviewData.loadPixelYear(into: store) }
        if defaults.bool(forKey: "FolioTrashSamples") { PreviewData.trashSamples(in: store) }
        if defaults.bool(forKey: "FolioHitchLog") { HitchMonitor.shared.start() }
        if let title = defaults.string(forKey: "FolioSeedTask") { _ = try? store.createTask(title: title, day: store.today) }
        if let title = defaults.string(forKey: "FolioSeedEntry") {
            _ = try? store.createEntry(title: title, body: "Seeded for a UI test.", day: store.today)
        }
        if let rename = defaults.string(forKey: "FolioRenameEntry"), let arrow = rename.range(of: "=>") {
            let old = String(rename[..<arrow.lowerBound]), new = String(rename[arrow.upperBound...])
            if let entry = store.allEntries().first(where: { $0.title == old }) {
                try? store.updateEntry(entry, title: new, body: entry.bodyMarkdown, categoryID: entry.categoryID)
            }
        }
        if let title = defaults.string(forKey: "FolioTrashEntry"), let entry = store.allEntries().first(where: { $0.title == title }) {
            store.trash(entry)
        }
        if let title = defaults.string(forKey: "FolioRestoreEntry"), let entry = store.trashedEntries().first(where: { $0.title == title }) {
            store.restoreFromTrash(entry)
        }
        // Part 6 tricky cases: an entry with N photos, and a very long entry.
        let photoCount = defaults.integer(forKey: "FolioSeedPhotoEntry")
        if photoCount > 0, !store.allEntries().contains(where: { $0.title == "Ten photos" }),
           let entry = try? store.createEntry(title: "Ten photos", body: "Every photo should arrive.", day: store.today) {
            for seed in 0..<min(photoCount, Entry.maximumPhotos) {
                if let jpeg = SampleImageRenderer.jpeg(seed: 40 + seed), let processed = try? PhotoProcessor().processSynchronously(jpeg) {
                    _ = try? store.addPhoto(processed, to: entry)
                }
            }
        }
        if defaults.bool(forKey: "FolioSeedLongEntry"), !store.allEntries().contains(where: { $0.title == "Very long entry" }) {
            let paragraph = "The train left at seven and the fields went by in long green bands, broken by rivers, villages and the odd startled heron. "
            _ = try? store.createEntry(title: "Very long entry", body: String(repeating: paragraph + "\n\n", count: 400), day: store.today)
        }
        if let avatar = defaults.string(forKey: "FolioAvatar"), store.settings().avatar != avatar {
            store.updateSettings { $0.avatar = avatar }
        }
        if let name = defaults.string(forKey: "displayName"), store.settings().displayName != name {
            store.updateSettings { $0.displayName = name }
        }
    }

    @MainActor
    static func apply(to calendar: CalendarModel, store: DiaryStore) {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "FolioSelectDay"), let day = DayKey(rawValue: raw) {
            calendar.jump(to: day.monthKey, selecting: day)
        }
        if let name = defaults.string(forKey: "FolioFilter"),
           let category = store.categories().first(where: { $0.name == name }) {
            calendar.filter = [category.id]
        }
        calendar.showsJumpSheet = defaults.bool(forKey: "FolioJumpSheet")
    }

    static var tab: AppTab? {
        switch UserDefaults.standard.string(forKey: "FolioTab") {
        case "calendar": .calendar
        case "journal": .journal
        case "todo": .todo
        case "profile": .profile
        case "tonight": .tonight
        default: nil
        }
    }

    static func string(_ key: String) -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    static var startsCollapsed: Bool {
        UserDefaults.standard.bool(forKey: "FolioCollapsed")
    }

    static var fakeNow: Date? {
        guard let value = UserDefaults.standard.string(forKey: "FolioNow") else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        return formatter.date(from: value)
    }
}
#endif
