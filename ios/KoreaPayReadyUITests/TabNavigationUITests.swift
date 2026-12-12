import XCTest

final class TabNavigationUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testThreeTabsExist() {
        let app = XCUIApplication()
        // Skip onboarding: the argument domain overrides the stored UserDefaults value.
        // English labels are asserted below, so pin the language whatever the device uses.
        app.launchArguments += ["-hasOnboarded", "YES", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        for title in ["Prepare", "Map", "Taxi"] {
            XCTAssertTrue(tabBar.buttons[title].exists, "Missing tab: \(title)")
        }

        tabBar.buttons["Taxi"].tap()
        XCTAssertTrue(app.buttons["taxi.from"].waitForExistence(timeout: 5))
    }
}
