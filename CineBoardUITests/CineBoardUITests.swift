import XCTest

/// Lightweight smoke test that proves the app launches into the TabBar.
final class CineBoardUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppLaunchesIntoTabBar() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["Główna"].waitForExistence(timeout: 8),
                      "Home tab button should appear after launch")
    }
}
