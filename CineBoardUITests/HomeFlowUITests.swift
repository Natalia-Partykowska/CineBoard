import XCTest

final class HomeFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testTrendingSectionVisibleAndPosterPushesDetail() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Trendy"].waitForExistence(timeout: 8),
                      "Home should show the Trendy section header")

        // Tap the first movie poster button inside the scroll view.
        let firstCard = app.scrollViews.firstMatch.buttons.firstMatch
        XCTAssertTrue(firstCard.waitForExistence(timeout: 5))
        firstCard.tap()

        // Detail screen markers: the heart toggle in nav bar is the most stable.
        XCTAssertTrue(app.buttons["detail.watchlistToggle"].waitForExistence(timeout: 5),
                      "Detail screen should expose the watchlist toggle")
    }
}
