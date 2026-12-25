import XCTest

/// The tap-everything sweep (December 2026, after a colour-wheel theme crashed build 168 on a
/// tester's iPhone at every tap). Each class is one design in light or dark, always with a
/// colour-wheel theme. On every tab it taps each button, then each button on the screen that
/// opens, and fails with the path if the app ever stops running. Leaving the app (Safari, Mail)
/// is not a failure; anything that wipes or exports data, or signs in or out, is skipped.
class TapEverythingSweep: XCTestCase {
    var design: String { "classic" }
    var dark: Bool { false }

    private var app: XCUIApplication!
    private var visited = Set<String>()
    private var taps = 0
    private var log: [String] = [] {
        didSet { print("SWEEP", log.last ?? "") }
    }

    static let skipped = ["delete", "erase", "remove", "reset", "sign out", "sign in", "log out", "export",
                          "share", "invite", "apple", "recovery", "lock", "face id", "passcode", "empty",
                          "restore", "deactivate", "close account", "camera", "scan", "dictat", "microphone",
                          "record", "feedback", "rate", "subscribe"]

    override func setUp() {
        continueAfterFailure = true
    }

    @MainActor
    func sweep() {
        launch()
        let tabs = app.buttons.allElementsBoundByIndex
            .map(\.identifier).filter { $0.hasPrefix("tab.") && $0 != "tab.add" }
        XCTAssertFalse(tabs.isEmpty, "the tab bar is there")
        var screens: [(name: String, path: [String])] = tabs.map { ($0, [$0]) }
        screens.append(("add", ["tab.add"]))
        if design != "classic" { screens.append(("profile", ["tab.calendar", "calendar.profile"])) }

        for screen in screens {
            guard reach(screen.path) else { continue }
            let roots = keys().filter { !visited.contains($0) }.prefix(30)
            for root in roots {
                visit(screen.path + [root], depth: 1)
            }
        }
        let summary = "\(design) \(dark ? "dark" : "light"): \(taps) taps\n" + log.joined(separator: "\n")
        XCTAssertGreaterThan(taps, 50, "the sweep found the buttons")
        let attachment = XCTAttachment(string: summary)
        attachment.name = "sweep"
        attachment.lifetime = .keepAlways
        add(attachment)
        print(summary)
    }

    @MainActor
    private func visit(_ path: [String], depth: Int) {
        guard let key = path.last, !visited.contains(key) else { return }
        visited.insert(key)
        guard reach(Array(path.dropLast())) else { return }
        let before = Set(keys())
        guard tap(key) else { return }
        guard alive(after: path) else { return }
        guard depth < 2 else { return }
        let children = keys().filter { !before.contains($0) && !visited.contains($0) }.prefix(12)
        for child in children {
            visit(path + [child], depth: depth + 1)
        }
    }

    // MARK: Moving about

    @MainActor
    private func launch() {
        app?.terminate()
        app = XCUIApplication()
        app.launchArguments = ["-FolioNow", "2026-12-17T10:00", "-hasOnboarded", "YES", "-FolioResetData", "YES",
                               "-FolioSampleData", "YES", "-FolioSkipGreeting", "YES", "-FolioNoTour", "YES",
                               "-FolioDesign", design, "-designGuideSeen", "YES",
                               "-com.apple.TipKit.HideAllTips", "1",
                               "-themeColor", "custom", "-themeCustomColor", "E0407A",
                               "-settings.theme", dark ? "dark" : "light",
                               "-AppleLocale", "en_GB", "-AppleLanguages", "(en-GB)"]
        app.launch()
        _ = app.buttons["tab.calendar"].waitForExistence(timeout: 20)
    }

    /// Fresh launch, then the taps that lead to a screen. False if a step isn't there any more.
    @MainActor
    private func reach(_ path: [String]) -> Bool {
        launch()
        for step in path {
            guard tap(step), alive(after: path) else { return false }
        }
        return true
    }

    @MainActor
    private func tap(_ key: String) -> Bool {
        let element = app.buttons[key].firstMatch
        guard element.waitForExistence(timeout: 3) else { return false }
        if !onScreen(element) { app.swipeUp() }
        guard onScreen(element) else { return false }
        element.tap()
        taps += 1
        dismissSystemAlert()
        return true
    }

    /// Whether the app is still running after the taps in `path`; a crash fails the test.
    @MainActor
    private func alive(after path: [String]) -> Bool {
        _ = app.wait(for: .notRunning, timeout: 1.2)
        switch app.state {
        case .notRunning:
            XCTFail("Folio crashed after: \(path.joined(separator: " → "))")
            log.append("CRASH  \(path.joined(separator: " → "))")
            return false
        case .runningForeground:
            log.append("ok     \(path.joined(separator: " → "))")
            return true
        default:
            log.append("left   \(path.joined(separator: " → "))")
            return false
        }
    }

    @MainActor
    private func dismissSystemAlert() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let alert = springboard.alerts.firstMatch
        guard alert.waitForExistence(timeout: 0.3) else { return }
        for label in ["Don’t Allow", "Don't Allow", "Not Now", "Cancel", "OK"] where alert.buttons[label].exists {
            alert.buttons[label].tap()
            return
        }
    }

    /// Inside the window, judged by frame: `isHittable` throws for off-screen list rows.
    @MainActor
    private func onScreen(_ element: XCUIElement) -> Bool {
        guard element.exists else { return false }
        let frame = element.frame
        return !frame.isEmpty && app.windows.firstMatch.frame.contains(CGPoint(x: frame.midX, y: frame.midY))
    }

    /// The buttons on screen, by identifier or label, minus the tab bar and anything destructive.
    /// Read from one snapshot of the app: asking for each button by index took minutes on a screen
    /// with hundreds of them, and no sweep finished in two hours on GitHub (25 Dec 2026).
    @MainActor
    private func keys() -> [String] {
        guard let root = try? app.snapshot() else {
            log.append("UNREAD the screen couldn't be read")
            return []
        }
        var seen = Set<String>()
        return buttons(in: root).compactMap { button -> String? in
            let frame = button.frame
            guard !frame.isEmpty, root.frame.contains(CGPoint(x: frame.midX, y: frame.midY)) else { return nil }
            let key = button.identifier.isEmpty ? button.label : button.identifier
            let words = (button.identifier + " " + button.label).lowercased()
            guard !key.isEmpty, !key.hasPrefix("tab."), seen.insert(key).inserted,
                  !Self.skipped.contains(where: words.contains) else { return nil }
            return key
        }
    }

    @MainActor
    private func buttons(in element: any XCUIElementSnapshot) -> [any XCUIElementSnapshot] {
        (element.elementType == .button ? [element] : []) + element.children.flatMap { buttons(in: $0) }
    }
}

final class TapEverythingClassicLightUITests: TapEverythingSweep {
    @MainActor func testTapEverything() { sweep() }
}

final class TapEverythingClassicDarkUITests: TapEverythingSweep {
    override var dark: Bool { true }
    @MainActor func testTapEverything() { sweep() }
}

final class TapEverythingDaylightLightUITests: TapEverythingSweep {
    override var design: String { "daylight" }
    @MainActor func testTapEverything() { sweep() }
}

final class TapEverythingDaylightDarkUITests: TapEverythingSweep {
    override var design: String { "daylight" }
    override var dark: Bool { true }
    @MainActor func testTapEverything() { sweep() }
}

final class TapEverythingAtlasUITests: TapEverythingSweep {
    override var design: String { "atlas" }
    override var dark: Bool { true }
    @MainActor func testTapEverything() { sweep() }
}
