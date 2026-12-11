import XCTest

final class ChecklistUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// Swipe right checks an item off; tapping it opens the detail screen.
    @MainActor
    func testSwipeRightChecksOffAndTapOpensDetail() {
        let app = XCUIApplication()
        // Argument domain: skip onboarding and the swipe hint, start with nothing checked.
        app.launchArguments += ["-hasOnboarded", "YES", "-hasLearnedSwipe", "YES", "-checkedItemIDs", "()"]
        app.launch()

        let row = app.buttons["checklist.arrival-to-city"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        let before = row.value as? String

        row.swipeRight()
        // A short swipe reveals the action instead of completing it.
        let action = app.buttons["checklist.swipeAction"]
        if action.waitForExistence(timeout: 2) { action.tap() }
        let changed = NSPredicate { _, _ in (row.value as? String) != before }
        wait(for: [XCTNSPredicateExpectation(predicate: changed, object: nil)], timeout: 5)

        row.tap()
        XCTAssertTrue(app.buttons["detail.toggle"].waitForExistence(timeout: 5))
    }
}
