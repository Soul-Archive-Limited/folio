import Foundation
import os

/// A look setting must never lock someone out of their diary (December 2026: a colour-wheel
/// theme crashed build 168 at every tap, and the tester deleted the app — and with it every
/// page — to get back in). A session that ends without the app going to the background ended
/// in a crash; after two in a row, the next launch puts the look settings back to Folio's
/// defaults before anything draws. The diary itself is never touched.
nonisolated enum CrashLoopGuard {
    static let runningKey = "crashGuard.running"
    static let crashesKey = "crashGuard.crashes"
    /// Settings that only change how Folio looks.
    static let lookKeys = [ThemeStore.choiceKey, ThemeStore.customKey]

    private static let logger = Logger(subsystem: "com.devilsense.folio", category: "crash-guard")

    /// First thing at launch, before any view or `ThemeStore` exists. True when it reset the look.
    @discardableResult
    static func appLaunched(defaults: UserDefaults = .standard) -> Bool {
        let crashed = defaults.bool(forKey: runningKey)
        let crashes = crashed ? defaults.integer(forKey: crashesKey) + 1 : 0
        defaults.set(true, forKey: runningKey)
        guard crashes >= 2 else {
            defaults.set(crashes, forKey: crashesKey)
            return false
        }
        for key in lookKeys { defaults.removeObject(forKey: key) }
        defaults.set(0, forKey: crashesKey)
        logger.fault("Two crashes in a row: look settings put back to the defaults")
        return true
    }

    /// The app is on screen again.
    static func sessionActive(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: runningKey)
    }

    /// iOS started Folio in the background: it may end this session at any time, which isn't a crash.
    static func ranInBackground(defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: runningKey)
    }

    /// The app went to the background: this session didn't crash.
    static func sessionEndedCleanly(defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: runningKey)
        defaults.set(0, forKey: crashesKey)
    }
}
