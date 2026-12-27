import Foundation
import Testing
@testable import Folio

@Suite("Crash-loop guard")
struct CrashLoopGuardTests {
    private func freshDefaults() -> UserDefaults {
        let name = "CrashLoopGuardTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test("Two crashes in a row put the theme back to Ink; the diary's settings stay")
    func twoCrashesResetTheLook() {
        let defaults = freshDefaults()
        defaults.set("custom", forKey: "themeColor")
        defaults.set("E0407A", forKey: "themeCustomColor")
        defaults.set("dark", forKey: "settings.theme")

        #expect(!CrashLoopGuard.appLaunched(defaults: defaults))   // first launch, then a crash
        #expect(!CrashLoopGuard.appLaunched(defaults: defaults))   // one crash so far, then another
        #expect(CrashLoopGuard.appLaunched(defaults: defaults))    // two in a row: reset
        #expect(defaults.string(forKey: "themeColor") == nil)
        #expect(defaults.string(forKey: "themeCustomColor") == nil)
        #expect(defaults.string(forKey: "settings.theme") == "dark")
    }

    @Test("Going to the background ends a session cleanly, so ordinary relaunches never reset")
    func cleanSessionsNeverReset() {
        let defaults = freshDefaults()
        defaults.set("rose", forKey: "themeColor")
        for _ in 0..<5 {
            #expect(!CrashLoopGuard.appLaunched(defaults: defaults))
            CrashLoopGuard.sessionEndedCleanly(defaults: defaults)
        }
        // One crash between clean sessions isn't a loop either.
        #expect(!CrashLoopGuard.appLaunched(defaults: defaults))
        #expect(!CrashLoopGuard.appLaunched(defaults: defaults))
        CrashLoopGuard.sessionEndedCleanly(defaults: defaults)
        #expect(!CrashLoopGuard.appLaunched(defaults: defaults))
        #expect(defaults.string(forKey: "themeColor") == "rose")
    }

    @Test("Background refreshes that iOS ends don't count as crashes")
    func backgroundLaunchesNeverReset() {
        let defaults = freshDefaults()
        defaults.set("rose", forKey: "themeColor")
        for _ in 0..<5 {
            #expect(!CrashLoopGuard.appLaunched(defaults: defaults))
            CrashLoopGuard.ranInBackground(defaults: defaults)
        }
        #expect(defaults.string(forKey: "themeColor") == "rose")
    }
}
