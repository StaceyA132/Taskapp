import XCTest

final class TaskappUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launch(_ options: String...) {
        app.launchArguments = ["-uiTesting"] + options
        app.launch()
    }

    private func addTask(_ title: String) {
        app.buttons["addTask"].tap()
        let field = app.descendants(matching: .any)["titleField"].firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(title)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["task-\(title)"].waitForExistence(timeout: 5))
    }

    func testAddEditTickReopenAndDelete() {
        launch("-reset")
        XCTAssertTrue(app.staticTexts["Nothing here yet"].waitForExistence(timeout: 5))

        addTask("Read")
        XCTAssertEqual(app.staticTexts["headline"].label, "1 to do today")

        app.buttons["task-Read"].tap()
        let field = app.descendants(matching: .any)["titleField"].firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("ing")
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["task-Reading"].waitForExistence(timeout: 5))

        app.buttons["tick-Reading"].tap()
        XCTAssertTrue(app.staticTexts["Done"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["headline"].label, "All clear today")

        app.terminate()
        launch()
        XCTAssertTrue(app.buttons["task-Reading"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Done"].exists)

        app.buttons["task-Reading"].swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Nothing here yet"].waitForExistence(timeout: 5))
    }

    func testABlankTitleCannotBeSaved() {
        launch("-reset")
        app.buttons["addTask"].tap()
        let field = app.descendants(matching: .any)["titleField"].firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("   ")
        XCTAssertFalse(app.buttons["Save"].isEnabled)
    }

    func testCalendarShowsAndAddsTasks() {
        launch("-reset")
        app.tabBars.buttons["Calendar"].tap()
        let month = app.staticTexts["month"]
        XCTAssertTrue(month.waitForExistence(timeout: 5))
        let thisMonth = month.label

        app.buttons["Next month"].tap()
        XCTAssertNotEqual(month.label, thisMonth)
        app.buttons["day-15"].tap()
        XCTAssertEqual(app.buttons["day-15"].value as? String, "No tasks")

        addTask("Plan trip")
        XCTAssertEqual(app.buttons["day-15"].value as? String, "1 to do")

        app.buttons["task-Plan trip"].swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        XCTAssertTrue(app.buttons["task-Plan trip"].waitForNonExistence(timeout: 5))
        XCTAssertEqual(app.buttons["day-15"].value as? String, "No tasks")
    }

    /// Saves the pictures used in the README as test attachments.
    func testScreenshots() {
        launch("-reset", "-sampleTasks")
        XCTAssertTrue(app.buttons["task-Call the dentist"].waitForExistence(timeout: 5))
        capture("tasks")

        app.buttons["task-Finish the lab write-up"].tap()
        XCTAssertTrue(app.buttons["Save"].waitForExistence(timeout: 5))
        capture("edit")
        app.buttons["Cancel"].tap()

        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.staticTexts["month"].waitForExistence(timeout: 5))
        capture("calendar")
    }

    private func capture(_ name: String) {
        // Give the sheet and tab animations time to finish.
        Thread.sleep(forTimeInterval: 1)
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
