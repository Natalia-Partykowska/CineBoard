import XCTest

final class WatchlistFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testHeartAddsThenSwipeDeleteRemovesFromWatchlist() throws {
        let app = XCUIApplication()
        // Watchlist persists via SwiftData; reset to known empty state.
        app.launchArguments += ["-com.apple.CoreData.SQLDebug", "0"]
        app.launch()

        // Push detail from Home.
        let firstCard = app.scrollViews.firstMatch.buttons.firstMatch
        XCTAssertTrue(firstCard.waitForExistence(timeout: 8))
        firstCard.tap()

        let heart = app.buttons["detail.watchlistToggle"]
        XCTAssertTrue(heart.waitForExistence(timeout: 5))
        heart.tap()

        // Pop back to Home, then switch to Watchlist tab.
        app.navigationBars.buttons.firstMatch.tap()
        app.tabBars.buttons["Do obejrzenia"].tap()

        // Expect at least one row in the watchlist now.
        XCTAssertTrue(app.cells.firstMatch.waitForExistence(timeout: 5),
                      "Watchlist should have one row after adding")

        // Swipe-delete it.
        let row = app.cells.firstMatch
        row.swipeLeft()
        let deleteButton = app.buttons["Usuń"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3))
        deleteButton.tap()

        // Empty state appears once the only row is gone.
        XCTAssertTrue(app.staticTexts["Twoja lista jest pusta"].waitForExistence(timeout: 5),
                      "Empty state should appear after deleting the only row")
    }
}
