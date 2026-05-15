import XCTest

final class SearchFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testSearchFiltersResultsAndOpensDetail() throws {
        let app = XCUIApplication()
        app.launch()

        app.tabBars.buttons["Szukaj"].tap()

        // Idle empty-state copy from stage1 §4.3.
        XCTAssertTrue(app.staticTexts["Wyszukaj swoje ulubione filmy"].waitForExistence(timeout: 5))

        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        searchField.tap()
        searchField.typeText("in")

        // Mock + 300 ms debounce; give it some slack.
        XCTAssertTrue(app.staticTexts["Inception"].waitForExistence(timeout: 4),
                      "Search 'in' should produce Inception once debounce fires")

        app.staticTexts["Inception"].tap()
        XCTAssertTrue(app.buttons["detail.watchlistToggle"].waitForExistence(timeout: 5))
    }
}
