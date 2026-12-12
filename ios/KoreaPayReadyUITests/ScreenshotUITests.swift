import XCTest

/// Drives the app through the App Store screenshot scenes.
/// Runs only from scripts/capture_screenshots.sh, which passes SHOT_LANG and
/// captures the simulator at each "SHOT:" marker this test prints.
final class ScreenshotUITests: XCTestCase {
    private struct Scene {
        let language: String
        let locale: String
        let profile: String
        /// The place search finds Korean places from English or Korean text; Japanese and Chinese queries return none.
        let query: String
    }

    private static let scenes: [String: Scene] = [
        "en": Scene(language: "en", locale: "en_US", profile: #"{"nationality":"US","cardBrands":["visa","mastercard"],"os":"iOS"}"#, query: "Gangnam Station"),
        "ko": Scene(language: "ko", locale: "ko_KR", profile: #"{"nationality":"US","cardBrands":["visa","mastercard"],"os":"iOS"}"#, query: "강남역"),
        "ja": Scene(language: "ja", locale: "ja_JP", profile: #"{"nationality":"JP","cardBrands":["jcb","visa"],"os":"iOS"}"#, query: "Gangnam Station"),
        "zh-Hans": Scene(language: "zh-Hans", locale: "zh_CN", profile: #"{"nationality":"CN","cardBrands":["unionPay","visa"],"os":"iOS"}"#, query: "Gangnam Station"),
    ]

    @MainActor
    func testScreenshotScenes() throws {
        guard let lang = ProcessInfo.processInfo.environment["SHOT_LANG"], let scene = Self.scenes[lang] else {
            throw XCTSkip("Only for scripts/capture_screenshots.sh")
        }
        continueAfterFailure = false
        let profileHex = Data(scene.profile.utf8).map { String(format: "%02x", $0) }.joined()

        let app = XCUIApplication()
        app.launchArguments += [
            "-AppleLanguages", "(\(scene.language))",
            "-AppleLocale", scene.locale,
            "-hasOnboarded", "YES",
            "-hasLearnedSwipe", "YES",
            "-profile", "<\(profileHex)>",
            "-checkedItemIDs", "(arrival-to-city,arrival-cash)",
        ]
        app.launch()

        XCTAssertTrue(app.buttons["checklist.transit-climate-card"].waitForExistence(timeout: 10))
        shot("01-checklist")

        // Bring the row clear of the tab bar; then retry, as a tap right after launch can land while the list settles.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45)))
        for _ in 0..<3 where !app.buttons["detail.toggle"].exists {
            app.buttons["checklist.transit-climate-card"].tap()
            _ = app.buttons["detail.toggle"].waitForExistence(timeout: 4)
        }
        XCTAssertTrue(app.buttons["detail.toggle"].exists)
        shot("02-detail")

        app.tabBars.buttons.element(boundBy: 2).tap()
        let to = app.buttons["taxi.to"]
        XCTAssertTrue(to.waitForExistence(timeout: 5))
        to.tap()
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(scene.query)
        let result = app.collectionViews.buttons.firstMatch
        XCTAssertTrue(result.waitForExistence(timeout: 15))
        result.tap()
        // The estimate sits below the map; the list builds it only once scrolled near.
        let start = app.buttons["taxi.startRide"]
        for _ in 0..<6 where !start.waitForExistence(timeout: 5) {
            app.swipeUp()
        }
        XCTAssertTrue(start.exists)
        // Lift the estimate clear of the tab bar.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.47)))
        Thread.sleep(forTimeInterval: 2) // map settles on the route
        shot("03-fair-fare")

        start.tap()
        print("SHOT-RIDE-STARTED")
        Thread.sleep(forTimeInterval: 150) // the script drives the simulator at city speed meanwhile
        shot("04-meter")
    }

    /// The script waits for this line, captures, then the test moves on.
    private func shot(_ name: String) {
        print("SHOT:\(name)")
        Thread.sleep(forTimeInterval: 6)
    }
}
