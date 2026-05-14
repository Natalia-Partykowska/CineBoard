import XCTest
@testable import CineBoard

final class MockMoviesAPITests: XCTestCase {

    func testFetchTrendingReturnsFixtures() async throws {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0    // skip 200 ms wait in tests

        let page = try await mock.fetchTrending(window: .week, page: 1)

        XCTAssertFalse(page.items.isEmpty, "Mock should return fixture movies")
        XCTAssertEqual(page.page, 1)
        XCTAssertGreaterThan(page.totalResults, 0)
    }

    func testShouldFailThrowsNetworkError() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0

        do {
            _ = try await mock.fetchTrending(window: .week, page: 1)
            XCTFail("Expected AppError.network to be thrown when shouldFail = true")
        } catch let error as AppError {
            guard case .network = error else {
                XCTFail("Expected .network case, got \(error)")
                return
            }
        } catch {
            XCTFail("Expected AppError, got \(error)")
        }
    }

    func testGenresListMatchesStage2Spec() async throws {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0

        let genres = try await mock.fetchGenres()

        XCTAssertFalse(genres.isEmpty)
        XCTAssertTrue(genres.contains(where: { $0.id == 28 && $0.name == "Action" }))
        XCTAssertTrue(genres.contains(where: { $0.id == 878 && $0.name == "Science Fiction" }))
    }

    func testFetchMovieDetailForPrebuiltFixture() async throws {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0

        let detail = try await mock.fetchMovie(id: 1003)

        XCTAssertEqual(detail.title, "Interstellar")
        XCTAssertGreaterThanOrEqual(detail.cast.count, 5)
        XCTAssertNotNil(detail.trailer)
        XCTAssertEqual(detail.trailer?.youtubeKey, "zSWdZVtXT7E")
        XCTAssertNotNil(detail.watchAvailability)
        XCTAssertTrue(detail.watchAvailability?.hasAny ?? false)
    }

    func testFetchMovieDetailSynthesizesForKnownSummary() async throws {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0

        let detail = try await mock.fetchMovie(id: 1001)

        XCTAssertEqual(detail.title, "Inception")
        XCTAssertFalse(detail.cast.isEmpty, "Synthesized detail should still carry cast")
        XCTAssertNotNil(detail.trailer)
    }

    func testFetchMovieDetailThrowsNotFoundForUnknownId() async {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0

        do {
            _ = try await mock.fetchMovie(id: 999_999)
            XCTFail("Expected AppError.notFound")
        } catch AppError.notFound {
            // success
        } catch {
            XCTFail("Expected AppError.notFound, got \(error)")
        }
    }

    func testFetchMoviesByGenreFilters() async throws {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0

        let page = try await mock.fetchMovies(genreId: 28, sortBy: .popularityDesc, page: 1)
        XCTAssertFalse(page.items.isEmpty)
        for movie in page.items {
            XCTAssertTrue(movie.genreIds.contains(28),
                          "Every result should match the requested genre")
        }
    }

    func testSearchEmptyQueryReturnsEmpty() async throws {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0

        let page = try await mock.search(query: "   ", page: 1)
        XCTAssertEqual(page.items.count, 0)
        XCTAssertEqual(page.totalResults, 0)
    }
}
