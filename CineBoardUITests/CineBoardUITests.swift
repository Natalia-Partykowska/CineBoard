import XCTest

final class CineBoardUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppLaunches() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(
            app.staticTexts["CineBoard"].waitForExistence(timeout: 5),
            "Expected the app's root text to appear after launch"
        )
    }
}
