import XCTest
@testable import CineBoard

@MainActor
final class GenresViewModelTests: XCTestCase {

    func testInitialStateIsIdle() {
        let repo = MoviesRepository(api: MockMoviesAPI())
        let vm = GenresViewModel(repository: repo)
        XCTAssertEqual(vm.state, .idle)
    }

    func testLoadSuccessPopulatesState() async {
        let repo = MoviesRepository(api: MockMoviesAPI())
        let vm = GenresViewModel(repository: repo)

        await vm.load()

        guard case .success(let genres) = vm.state else {
            XCTFail("Expected .success"); return
        }
        XCTAssertFalse(genres.isEmpty)
        XCTAssertTrue(genres.contains { $0.name == "Action" })
    }

    func testLoadFailurePropagates() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let repo = MoviesRepository(api: mock)
        let vm = GenresViewModel(repository: repo)

        await vm.load()

        guard case .failure = vm.state else {
            XCTFail("Expected .failure"); return
        }
    }

    func testLoadIsIdempotentAfterSuccess() async {
        let counting = CountingMockAPI()
        let repo = MoviesRepository(api: counting)
        let vm = GenresViewModel(repository: repo)

        await vm.load()
        await vm.load()
        await vm.load()

        XCTAssertEqual(counting.fetchGenresCalls, 1)
    }

    func testRetryRefetchesEvenAfterFailure() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let counting = CountingMockAPI(wrapping: mock)
        let repo = MoviesRepository(api: counting)
        let vm = GenresViewModel(repository: repo)

        await vm.load()
        XCTAssertEqual(counting.fetchGenresCalls, 1)
        mock.shouldFail = false
        await vm.retry()
        XCTAssertEqual(counting.fetchGenresCalls, 2)
        guard case .success = vm.state else {
            XCTFail("Expected .success after retry"); return
        }
    }
}
