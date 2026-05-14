import XCTest
@testable import CineBoard

@MainActor
final class MovieDetailViewModelTests: XCTestCase {

    func testInitialStateIsIdle() {
        let repo = MoviesRepository(api: MockMoviesAPI())
        let vm = MovieDetailViewModel(movieId: 1003, repository: repo)
        XCTAssertEqual(vm.state, .idle)
    }

    func testLoadHappyPath() async {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)
        let vm = MovieDetailViewModel(movieId: 1003, repository: repo)

        await vm.load()

        guard case .success(let detail) = vm.state else {
            XCTFail("Expected .success, got \(vm.state)"); return
        }
        XCTAssertEqual(detail.id, 1003)
        XCTAssertEqual(detail.title, "Interstellar")
    }

    func testLoadFailurePath() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let repo = MoviesRepository(api: mock)
        let vm = MovieDetailViewModel(movieId: 1003, repository: repo)

        await vm.load()

        guard case .failure(let error) = vm.state else {
            XCTFail("Expected .failure"); return
        }
        guard case .network = error else {
            XCTFail("Expected .network, got \(error)"); return
        }
    }

    func testRepositoryCacheHitAvoidsSecondFetch() async {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)
        let vm = MovieDetailViewModel(movieId: 1003, repository: repo)

        await vm.load()
        await vm.load()
        await vm.load()

        XCTAssertEqual(counting.fetchMovieCalls, 1,
                       "Repository cache should prevent re-fetch on repeated loads")
    }

    func testRetryBypassesCache() async {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)
        let vm = MovieDetailViewModel(movieId: 1003, repository: repo)

        await vm.load()
        await vm.retry()

        XCTAssertEqual(counting.fetchMovieCalls, 2,
                       "retry() should force a fresh fetch")
    }

    func testNotFoundErrorPropagates() async {
        let repo = MoviesRepository(api: MockMoviesAPI())
        let vm = MovieDetailViewModel(movieId: 999_999, repository: repo)

        await vm.load()

        guard case .failure(.notFound) = vm.state else {
            XCTFail("Expected .failure(.notFound), got \(vm.state)"); return
        }
    }
}
