import Foundation

/// Whether Folio shows to-dos (owner request, December 2026): chosen in onboarding, and any time
/// in Profile → To-do. Off only hides them — the To-do tab, and tasks on days, in search, widgets
/// and reminders. Nothing is deleted: tasks keep syncing and exporting, and come back when it's
/// turned on. Follows the account with the rest of `LookSettings`.
nonisolated enum TodoSetting {
    static let key = "showsTodo"

    static func isOn(in defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: key) == nil || defaults.bool(forKey: key)
    }
}
