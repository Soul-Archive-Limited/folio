import XCTest

/// The pages inside Profile share the root's glass panels (owner request, December 2026). Their
/// menus, switches, sheets and dialogs still work there, in every design.
final class SettingsPagesUITests: XCTestCase {
    @MainActor func testClassic() { check("classic") }
    @MainActor func testDaylight() { check("daylight") }
    @MainActor func testAtlas() { check("atlas") }

    @MainActor
    private func check(_ design: String) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.resetAuthorizationStatus(for: .calendar)
        app.launchArguments = ["-FolioNow", "2026-10-27T09:30", "-hasOnboarded", "YES", "-FolioResetData", "YES", "-FolioSampleData", "YES",
                               "-FolioResetAccount", "YES", "-FolioSkipGreeting", "YES", "-FolioNoTour", "YES", "-FolioDesign", design,
                               "-designGuideSeen", "YES", "-com.apple.TipKit.HideAllTips", "1", "-AppleLocale", "en_GB", "-AppleLanguages", "(en-GB)"]
        app.launch()
        let profile = design == "classic" ? app.buttons["tab.profile"] : app.buttons["Profile"]
        XCTAssertTrue(profile.waitForExistence(timeout: 20))
        profile.tap()

        open("appearance", in: app)
        let season = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Season effect'")).firstMatch
        XCTAssertTrue(season.waitForExistence(timeout: 5))
        season.tap()
        app.buttons["Winter"].tap()
        XCTAssertTrue(app.buttons["Season effect, Winter"].waitForExistence(timeout: 5), "the row shows the choice")
        season.tap()
        app.buttons["Auto"].tap()
        XCTAssertTrue(app.buttons["Season effect, Auto"].waitForExistence(timeout: 5))
        keepScreenshot("\(design)-appearance")
        app.navigationBars.buttons.firstMatch.tap()

        open("notifications", in: app)
        let events = app.switches["Show Apple Calendar events"]
        XCTAssertTrue(events.waitForExistence(timeout: 5))
        let explainer = app.staticTexts["iOS will ask next."]
        events.switches.firstMatch.tap()
        // A busy Simulator (GitHub's) can miss a tap while the page is still sliding in.
        if !explainer.waitForExistence(timeout: 5) { events.switches.firstMatch.tap() }
        XCTAssertTrue(explainer.waitForExistence(timeout: 5), "Folio explains before iOS asks")
        app.buttons["Not now"].tap()
        XCTAssertTrue(explainer.waitForNonExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        open("data", in: app)
        let erase = app.buttons["Erase data on this iPhone"]
        XCTAssertTrue(erase.waitForExistence(timeout: 5))
        erase.tap()
        XCTAssertTrue(app.buttons["Erase data"].waitForExistence(timeout: 5), "erasing always asks first")
        keepScreenshot("\(design)-erase")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12)).tap()
        XCTAssertTrue(app.buttons["Erase data"].waitForNonExistence(timeout: 5))
        app.buttons["profile-recently-deleted"].tap()
        XCTAssertTrue(app.navigationBars["Recently Deleted"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func open(_ page: String, in app: XCUIApplication) {
        let row = app.buttons["profile.page.\(page)"]
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        if !row.isHittable { app.swipeUp() }
        row.tap()
    }

    @MainActor
    private func keepScreenshot(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
