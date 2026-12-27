import Foundation

/// What App Intents need from the running app (Batch J). Set once in `FolioApp.init`, which
/// also runs when Siri or Shortcuts launch Folio in the background.
@MainActor
enum AppServices {
    /// The diary, or nil while the iPhone is locked and it's sealed.
    static var openStore: () -> DiaryStore? = { nil }
}
