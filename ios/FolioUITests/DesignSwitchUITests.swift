import XCTest

/// Batch P: one diary, three designs. Switch Classic → Daylight → Atlas → Classic from Profile,
/// use each design's own pieces (Tonight's check-in, Daylight's add-under-a-day, Atlas's day
/// view), and check that everything written in one design is there in the others.
final class DesignSwitchUITests: XCTestCase {
    @MainActor
    func testSwitchingDesignsKeepsEverything() throws {
        let app = XCUIApplication()
        let page = "Lighthouse at dusk"
        app.launchArguments = ["-FolioNow", "2026-12-08T20:30", "-hasOnboarded", "YES", "-FolioResetData", "YES", "-FolioSkipGreeting", "YES",
                               "-FolioNoTour", "YES", "-com.apple.TipKit.HideAllTips", "1", "-FolioToastSeconds", "6",
                               "-FolioSeedEntry", page, "-AppleLocale", "en_GB", "-AppleLanguages", "(en-GB)"]
        app.launch()
        let tabs = app.tabBars.firstMatch
        XCTAssertTrue(tabs.buttons["Calendar"].waitForExistence(timeout: 20))
        XCTAssertFalse(tabs.buttons["Tonight"].exists, "Classic keeps its four tabs")

        // Classic → Daylight from Profile → Design.
        choose("daylight", in: app)
        XCTAssertTrue(tabs.buttons["Tonight"].waitForExistence(timeout: 5), "Daylight adds Tonight")
        XCTAssertFalse(tabs.buttons["Profile"].exists, "Daylight opens Profile from the calendar")

        // Daylight: a plain line under today goes on today, not the inbox.
        tabs.buttons["Calendar"].tap()
        let field = app.textFields["daylight.addTask"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        if !field.isHittable { app.swipeUp() }
        field.tap()
        field.typeText("Buy flowers\n")
        XCTAssertTrue(app.staticTexts["Buy flowers"].waitForExistence(timeout: 5), "the to-do shows under today")

        // Tonight: a mood and a line become a page on today.
        tabs.buttons["Tonight"].tap()
        XCTAssertTrue(app.staticTexts["How was today?"].waitForExistence(timeout: 5))
        app.buttons["Good"].firstMatch.tap()
        let line = app.textFields["tonight.line"]
        line.tap()
        line.typeText("Walked home by the sea")
        app.buttons["tonight.keep"].tap()
        XCTAssertTrue(app.staticTexts["A good day"].waitForExistence(timeout: 5), "kept as a page")
        XCTAssertTrue(app.staticTexts["Buy flowers"].exists, "today's open to-do is listed")

        // Daylight → Atlas: always dark, months in Journal, a day opens full screen.
        choose("atlas", in: app)
        tabs.buttons["Calendar"].tap()
        let today = app.buttons["atlas.today"]
        XCTAssertTrue(today.waitForExistence(timeout: 10))
        if !today.isHittable { app.swipeUp() }
        today.tap()
        XCTAssertTrue(app.textViews["atlas.line"].waitForExistence(timeout: 5) || app.textFields["atlas.line"].waitForExistence(timeout: 1))
        XCTAssertTrue(app.staticTexts["A good day"].exists, "Tonight's page is in Atlas's day")
        XCTAssertTrue(app.staticTexts[page].exists, "the Classic page is in Atlas's day")
        app.navigationBars.buttons.firstMatch.tap()

        // Atlas → Classic: four tabs again, and every page and to-do is still there.
        choose("classic", in: app)
        XCTAssertTrue(tabs.buttons["Tonight"].waitForNonExistence(timeout: 5), "Classic drops Tonight")
        tabs.buttons["Journal"].tap()
        XCTAssertTrue(app.staticTexts[page].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["A good day"].exists)
        tabs.buttons["To-do"].tap()
        XCTAssertTrue(app.staticTexts["Buy flowers"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func choose(_ design: String, in app: XCUIApplication) {
        // Classic has a Profile tab; Daylight and Atlas open Profile from the calendar's header.
        let tabs = app.tabBars.firstMatch
        if tabs.buttons["Profile"].exists {
            tabs.buttons["Profile"].tap()
        } else {
            tabs.buttons["Calendar"].tap()
            let profile = app.buttons["calendar.profile"]
            XCTAssertTrue(profile.waitForExistence(timeout: 10))
            profile.tap()
        }
        let row = app.buttons["profile.page.design"]
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        row.tap()
        let card = app.buttons["design.\(design)"]
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        if !card.isHittable { app.swipeUp() }
        card.tap()
        XCTAssertTrue(card.isSelected, "\(design) is picked")
        let back = app.navigationBars.buttons.firstMatch
        if back.exists { back.tap() }
        let done = app.buttons["profile.done"]
        if done.waitForExistence(timeout: 2) { done.tap() }
    }
}
