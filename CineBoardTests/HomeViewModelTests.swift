import XCTest
@testable import CineBoard

@MainActor
final class HomeViewModelTests: XCTestCase {

    func testInitialStateIsIdle() {
        let vm = HomeViewModel(api: MockMoviesAPI())
        XCTAssertEqual(vm.trending, .idle)
        XCTAssertEqual(vm.popular, .idle)
        XCTAssertEqual(vm.upcoming, .idle)
        XCTAssertEqual(vm.topRated, .idle)
    }

    func testLoadAllSuccessPopulatesAllFourSections() async {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0
        let vm = HomeViewModel(api: mock)

        await vm.loadAll()

        guard case .success(let trending) = vm.trending else {
            XCTFail("trending should be .success, got \(vm.trending)"); return
        }
        XCTAssertFalse(trending.isEmpty)

        guard case .success(let popular) = vm.popular else {
            XCTFail("popular should be .success"); return
        }
        XCTAssertFalse(popular.isEmpty)

        guard case .success = vm.upcoming else {
            XCTFail("upcoming should be .success"); return
        }
        guard case .success = vm.topRated else {
            XCTFail("topRated should be .success"); return
        }
    }

    func testLoadAllPropagatesFailureToAllSections() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let vm = HomeViewModel(api: mock)

        await vm.loadAll()

        for state in [vm.trending, vm.popular, vm.upcoming, vm.topRated] {
            guard case .failure(let error) = state else {
                XCTFail("Every section should be .failure, got \(state)"); return
            }
            guard case .network = error else {
                XCTFail("Expected .network, got \(error)"); return
            }
        }
    }

    func testLoadAllFiresAllFourEndpoints() async {
        let counting = CountingMockAPI()
        let vm = HomeViewModel(api: counting)

        await vm.loadAll()

        XCTAssertEqual(counting.fetchTrendingCalls, 1)
        XCTAssertEqual(counting.fetchPopularCalls, 1)
        XCTAssertEqual(counting.fetchUpcomingCalls, 1)
        XCTAssertEqual(counting.fetchTopRatedCalls, 1)
    }

    func testRetryFailedOnlyRefetchesFailedSections() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let counting = CountingMockAPI(wrapping: mock)
        let vm = HomeViewModel(api: counting)

        await vm.loadAll()
        XCTAssertEqual(counting.fetchTrendingCalls, 1)
        XCTAssertEqual(counting.fetchPopularCalls, 1)

        mock.shouldFail = false
        await vm.retryFailed()

        XCTAssertEqual(counting.fetchTrendingCalls, 2)
        XCTAssertEqual(counting.fetchPopularCalls, 2)
        XCTAssertEqual(counting.fetchUpcomingCalls, 2)
        XCTAssertEqual(counting.fetchTopRatedCalls, 2)

        for state in [vm.trending, vm.popular, vm.upcoming, vm.topRated] {
            guard case .success = state else {
                XCTFail("Expected .success after retry, got \(state)"); return
            }
        }
    }

    func testRetryFailedSkipsAlreadySuccessfulSections() async {
        let counting = CountingMockAPI()
        let vm = HomeViewModel(api: counting)

        await vm.loadAll()
        XCTAssertEqual(counting.fetchTrendingCalls, 1)

        await vm.retryFailed()
        XCTAssertEqual(counting.fetchTrendingCalls, 1, "Already-successful section should not be re-fetched")
        XCTAssertEqual(counting.fetchPopularCalls, 1)
        XCTAssertEqual(counting.fetchUpcomingCalls, 1)
        XCTAssertEqual(counting.fetchTopRatedCalls, 1)
    }

    func testRetryFailedRefetchesOnlyFailedSectionsInMixedState() async {
        let selective = SelectiveFailMockAPI()
        selective.failTrending = true   // these two fail on loadAll
        selective.failUpcoming = true

        let vm = HomeViewModel(api: selective)
        await vm.loadAll()

        XCTAssertEqual(selective.fetchTrendingCalls, 1)
        XCTAssertEqual(selective.fetchPopularCalls, 1)
        XCTAssertEqual(selective.fetchUpcomingCalls, 1)
        XCTAssertEqual(selective.fetchTopRatedCalls, 1)

        guard case .failure = vm.trending else { XCTFail("trending should be .failure"); return }
        guard case .success = vm.popular else { XCTFail("popular should be .success"); return }
        guard case .failure = vm.upcoming else { XCTFail("upcoming should be .failure"); return }
        guard case .success = vm.topRated else { XCTFail("topRated should be .success"); return }

        selective.failTrending = false
        selective.failUpcoming = false
        await vm.retryFailed()

        XCTAssertEqual(selective.fetchTrendingCalls, 2, "Trending was failed — should be re-fetched")
        XCTAssertEqual(selective.fetchUpcomingCalls, 2, "Upcoming was failed — should be re-fetched")

        XCTAssertEqual(selective.fetchPopularCalls, 1, "Popular was successful — must NOT be re-fetched")
        XCTAssertEqual(selective.fetchTopRatedCalls, 1, "TopRated was successful — must NOT be re-fetched")

        for state in [vm.trending, vm.popular, vm.upcoming, vm.topRated] {
            guard case .success = state else {
                XCTFail("Expected .success, got \(state)"); return
            }
        }
    }
}

@MainActor
private final class SelectiveFailMockAPI: MoviesAPI {
    var failTrending = false
    var failPopular = false
    var failUpcoming = false
    var failTopRated = false

    private(set) var fetchTrendingCalls = 0
    private(set) var fetchPopularCalls = 0
    private(set) var fetchUpcomingCalls = 0
    private(set) var fetchTopRatedCalls = 0

    private let underlying: MoviesAPI = {
        let m = MockMoviesAPI()
        m.artificialLatencyNanos = 0
        return m
    }()

    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie> {
        fetchTrendingCalls += 1
        if failTrending { throw AppError.network(URLError(.notConnectedToInternet)) }
        return try await underlying.fetchTrending(window: window, page: page)
    }
    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie> {
        fetchPopularCalls += 1
        if failPopular { throw AppError.network(URLError(.notConnectedToInternet)) }
        return try await underlying.fetchPopular(page: page)
    }
    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie> {
        fetchUpcomingCalls += 1
        if failUpcoming { throw AppError.network(URLError(.notConnectedToInternet)) }
        return try await underlying.fetchUpcoming(page: page)
    }
    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie> {
        fetchTopRatedCalls += 1
        if failTopRated { throw AppError.network(URLError(.notConnectedToInternet)) }
        return try await underlying.fetchTopRated(page: page)
    }

    func search(query: String, page: Int) async throws -> PaginatedPage<Movie> {
        try await underlying.search(query: query, page: page)
    }
    func fetchMovie(id: Int) async throws -> MovieDetail {
        try await underlying.fetchMovie(id: id)
    }
    func fetchGenres() async throws -> [Genre] {
        try await underlying.fetchGenres()
    }
    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie> {
        try await underlying.fetchMovies(genreId: genreId, sortBy: sortBy, page: page)
    }
}
