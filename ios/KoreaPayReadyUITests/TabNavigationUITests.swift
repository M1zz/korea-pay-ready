import XCTest

final class TabNavigationUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testThreeTabsExist() {
        let app = XCUIApplication()
        // Skip onboarding: the argument domain overrides the stored UserDefaults value.
        app.launchArguments += ["-hasOnboarded", "YES"]
        app.launch()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        for title in ["Prepare", "Map", "Taxi"] {
            XCTAssertTrue(tabBar.buttons[title].exists, "Missing tab: \(title)")
        }

        tabBar.buttons["Taxi"].tap()
        XCTAssertTrue(app.staticTexts["Fair Fare is coming"].waitForExistence(timeout: 5))
    }
}
