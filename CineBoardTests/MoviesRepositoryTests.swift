import XCTest
@testable import CineBoard

@MainActor
final class MoviesRepositoryTests: XCTestCase {

    func testGenresLoadIsIdempotent() async throws {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)

        try await repo.loadGenresIfNeeded()
        try await repo.loadGenresIfNeeded()
        try await repo.loadGenresIfNeeded()

        XCTAssertEqual(counting.fetchGenresCalls, 1)
        XCTAssertFalse(repo.genres.isEmpty)
    }

    func testMovieDetailIsCached() async throws {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)

        _ = try await repo.movie(id: 1003)
        _ = try await repo.movie(id: 1003)
        _ = try await repo.movie(id: 1003)

        XCTAssertEqual(counting.fetchMovieCalls, 1)
        XCTAssertEqual(repo.cachedDetailCount, 1)
    }

    func testForceRefetchBypassesCache() async throws {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)

        _ = try await repo.movie(id: 1003)
        _ = try await repo.movie(id: 1003, force: true)

        XCTAssertEqual(counting.fetchMovieCalls, 2)
    }
}
