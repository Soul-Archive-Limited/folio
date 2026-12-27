import SwiftData
import UIKit

/// The diary and everything that hangs off it, opened together.
struct OpenDiary {
    let container: ModelContainer
    let store: DiaryStore
    let account: AccountModel
    let sync: SyncEngine

    init() {
        var isTemporary = false
        do {
            container = try FolioPersistence.makeContainer()
        } catch {
            // Keep the app usable rather than crashing; nothing is written to the broken store.
            FolioPersistence.logger.fault("Persistent store failed to open: \(String(describing: type(of: error)), privacy: .public)")
            isTemporary = true
            container = (try? FolioPersistence.makeContainer(inMemory: true))
                ?? { fatalError("SwiftData could not create even an in-memory store") }()
        }
        store = DiaryStore(context: container.mainContext, trashClockDefaults: .standard)
        store.isTemporary = isTemporary
        #if DEBUG
        DebugLaunchOptions.apply(to: store)
        #endif
        account = AccountModel()
        sync = SyncEngine(store: store, account: account)
    }
}

/// Opens the diary once its files can be read. iOS can start Folio in the background while the
/// iPhone is locked, when the store is sealed (SPEC §13.9): nothing opens then, and the real
/// diary opens as soon as the iPhone is unlocked (DECISIONS 364).
@Observable
final class DiaryLauncher {
    private(set) var diary: OpenDiary?
    @ObservationIgnored private let isSealed: () -> Bool

    init(isSealed: @escaping () -> Bool = { FolioPersistence.isSealed() }) {
        self.isSealed = isSealed
        open()
    }

    /// The open diary, opening it now if the iPhone has been unlocked since the last try.
    @discardableResult
    func open() -> OpenDiary? {
        if diary == nil, !isSealed() { diary = OpenDiary() }
        return diary
    }

    /// The purge and, when signed in, a sync — only while the store's files are readable
    /// (DECISIONS 100).
    func backgroundRefresh() async {
        CrashLoopGuard.ranInBackground()
        guard UIApplication.shared.isProtectedDataAvailable, let diary = open() else {
            TrashMaintenance.scheduleRefresh(signedIn: true)
            return
        }
        TrashMaintenance.purgeIfPossible(diary.store)
        WidgetSnapshotWriter.shared.start(store: diary.store)
        await diary.sync.backgroundRefresh()
        let signedIn = diary.account.isSignedIn
        TrashMaintenance.scheduleRefresh(signedIn: signedIn, changesWaiting: signedIn && !diary.sync.isUpToDate)
    }
}
