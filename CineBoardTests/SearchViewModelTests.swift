import XCTest
@testable import CineBoard

@MainActor
final class SearchViewModelTests: XCTestCase {

    func testEmptyQueryStaysIdle() async {
        let vm = SearchViewModel(api: MockMoviesAPI())
        vm.query = ""
        await vm.performSearch()
        XCTAssertEqual(vm.results, .idle)
    }

    func testWhitespaceQueryStaysIdle() async {
        let vm = SearchViewModel(api: MockMoviesAPI())
        vm.query = "   "
        await vm.performSearch()
        XCTAssertEqual(vm.results, .idle)
    }

    func testValidQueryReturnsResults() async {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0
        let vm = SearchViewModel(api: mock)

        vm.query = "Inception"
        await vm.performSearch()

        guard case .success(let movies) = vm.results else {
            XCTFail("Expected .success, got \(vm.results)"); return
        }
        XCTAssertTrue(movies.contains { $0.title == "Inception" })
    }

    func testFailurePropagates() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let vm = SearchViewModel(api: mock)

        vm.query = "anything"
        await vm.performSearch()

        guard case .failure(let error) = vm.results else {
            XCTFail("Expected .failure"); return
        }
        guard case .network = error else {
            XCTFail("Expected .network, got \(error)"); return
        }
    }

    func testDebounceCoalescesRapidKeystrokes() async throws {
        let counting = CountingMockAPI()
        let vm = SearchViewModel(api: counting, debounceMillis: 80)

        vm.query = "I"
        vm.query = "In"
        vm.query = "Inc"
        vm.query = "Ince"
        vm.query = "Inception"

        try await Task.sleep(nanoseconds: 250_000_000)

        XCTAssertEqual(counting.searchCalls, 1,
                       "5 rapid keystrokes should debounce to one search call")
        XCTAssertEqual(counting.lastSearchQuery, "Inception")
    }

    func testIdenticalQueryAfterDebounceDoesNotRefire() async throws {
        let counting = CountingMockAPI()
        let vm = SearchViewModel(api: counting, debounceMillis: 50)

        vm.query = "Inception"
        try await Task.sleep(nanoseconds: 150_000_000)
        XCTAssertEqual(counting.searchCalls, 1)

        vm.query = "Inception"
        try await Task.sleep(nanoseconds: 150_000_000)
        XCTAssertEqual(counting.searchCalls, 1, "Same query should not re-fire")
    }
}

@MainActor
private final class ScheduledLatencyMockAPI: MoviesAPI {
    private var latencies: [UInt64]
    private(set) var queriesSeen: [String] = []

    init(latenciesNanos: [UInt64]) {
        self.latencies = latenciesNanos
    }

    func search(query: String, page: Int) async throws -> PaginatedPage<Movie> {
        let latency = latencies.isEmpty ? 0 : latencies.removeFirst()
        queriesSeen.append(query)
        if latency > 0 {
            try? await Task.sleep(nanoseconds: latency)
        }
        let movie = Movie(
            id: queriesSeen.count,
            title: "Result for \(query)",
            originalTitle: nil,
            overview: "",
            posterURL: nil,
            backdropURL: nil,
            releaseDate: nil,
            releaseYear: nil,
            rating: 0,
            voteCount: 0,
            genreIds: [],
            originalLanguage: nil
        )
        return PaginatedPage(page: 1, totalPages: 1, totalResults: 1, items: [movie])
    }

    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchMovie(id: Int) async throws -> MovieDetail { throw AppError.unknown }
    func fetchGenres() async throws -> [Genre] { throw AppError.unknown }
    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie> {
        throw AppError.unknown
    }
}
