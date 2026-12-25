import XCTest

/// "+" opens a page directly, with Scan inside it; and To-do can be hidden and brought back
/// with its tasks (owner request, December 2026).
final class TodoSwitchUITests: XCTestCase {
    @MainActor
    private func launch(_ design: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-FolioNow", "2026-10-27T09:30", "-hasOnboarded", "YES", "-FolioResetData", "YES", "-FolioSampleData", "YES",
                               "-FolioSkipGreeting", "YES", "-FolioNoTour", "YES", "-FolioDesign", design, "-designGuideSeen", "YES",
                               "-todoFoldedGroups", "()",
                               "-com.apple.TipKit.HideAllTips", "1", "-AppleLocale", "en_GB", "-AppleLanguages", "(en-GB)"]
        app.launch()
        return app
    }

    @MainActor
    func testPlusOpensThePageInEveryDesign() {
        for design in ["classic", "daylight", "atlas"] {
            let app = launch(design)
            let add = app.buttons["tab.add"]
            XCTAssertTrue(add.waitForExistence(timeout: 20))
            add.tap()
            XCTAssertTrue(app.buttons["composer.mood"].waitForExistence(timeout: 5), "\(design): + opens the page itself")
            app.buttons["composer.camera"].tap()
            let scan = app.buttons["Scan a paper page"]
            XCTAssertTrue(scan.waitForExistence(timeout: 5), "\(design): the camera button offers Scan")
            scan.tap()
            XCTAssertTrue(app.buttons["Choose photos of pages"].waitForExistence(timeout: 5))
            app.navigationBars["Bring in a page"].buttons["Cancel"].tap()
            XCTAssertTrue(app.buttons["composer.mood"].waitForExistence(timeout: 5), "\(design): back on the page")
            app.terminate()
        }
    }

    @MainActor
    func testTodoHidesAndComesBack() {
        let app = launch("classic")
        XCTAssertTrue(app.buttons["tab.todo"].waitForExistence(timeout: 20))
        app.buttons["tab.todo"].tap()
        let task = app.staticTexts["Book dentist"]
        XCTAssertTrue(task.waitForExistence(timeout: 5))

        app.buttons["tab.profile"].tap()
        app.buttons["profile.page.todo"].tap()
        let toggle = app.switches["profile.showsTodo"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        toggle.switches.firstMatch.tap()
        XCTAssertTrue(app.buttons["tab.todo"].waitForNonExistence(timeout: 5), "the tab goes")
        app.buttons["tab.calendar"].tap()
        XCTAssertFalse(task.waitForExistence(timeout: 2), "and tasks leave the calendar")

        app.buttons["tab.profile"].tap()
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        toggle.switches.firstMatch.tap()
        XCTAssertTrue(app.buttons["tab.todo"].waitForExistence(timeout: 5))
        app.buttons["tab.todo"].tap()
        XCTAssertTrue(task.waitForExistence(timeout: 5), "every task is still there")
    }
}
