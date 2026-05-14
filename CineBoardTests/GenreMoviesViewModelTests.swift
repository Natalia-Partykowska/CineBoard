import XCTest
@testable import CineBoard

@MainActor
final class GenreMoviesViewModelTests: XCTestCase {

    func testInitialStateIsIdle() {
        let vm = GenreMoviesViewModel(genreId: 28, api: MockMoviesAPI())
        XCTAssertEqual(vm.state, .idle)
        XCTAssertTrue(vm.accumulated.isEmpty)
    }

    func testLoadFirstPageSuccess() async {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0
        let vm = GenreMoviesViewModel(genreId: 28, api: mock)

        await vm.loadFirstPage()

        guard case .success(let page) = vm.state else {
            XCTFail("Expected .success"); return
        }
        XCTAssertFalse(page.items.isEmpty)
        XCTAssertEqual(page.items.count, vm.accumulated.count)
        for movie in vm.accumulated {
            XCTAssertTrue(movie.genreIds.contains(28))
        }
    }

    func testLoadFirstPageFailure() async {
        let mock = MockMoviesAPI(shouldFail: true)
        mock.artificialLatencyNanos = 0
        let vm = GenreMoviesViewModel(genreId: 28, api: mock)

        await vm.loadFirstPage()

        guard case .failure = vm.state else {
            XCTFail("Expected .failure"); return
        }
    }

    func testLoadMoreAppendsAcrossPages() async {
        let paginated = MultiPageStubAPI(pageSize: 3, totalPages: 3)
        let vm = GenreMoviesViewModel(genreId: 28, api: paginated)

        await vm.loadFirstPage()
        XCTAssertEqual(vm.accumulated.count, 3)
        XCTAssertEqual(vm.accumulated.map(\.id), [100, 101, 102])

        await vm.loadMore()
        XCTAssertEqual(vm.accumulated.count, 6)
        XCTAssertEqual(vm.accumulated.map(\.id), [100, 101, 102, 200, 201, 202])

        await vm.loadMore()
        XCTAssertEqual(vm.accumulated.count, 9)
        XCTAssertEqual(vm.accumulated.map(\.id), [100, 101, 102, 200, 201, 202, 300, 301, 302])

        XCTAssertEqual(Set(vm.accumulated.map(\.id)).count, vm.accumulated.count,
                       "Every paginated movie should appear exactly once")

        await vm.loadMore()
        XCTAssertEqual(vm.accumulated.count, 9)
        XCTAssertEqual(paginated.fetchCount, 3, "loadMore on the last page should be a no-op")
    }

    func testLoadMoreErrorPreservesExistingList() async {
        let stub = MultiPageStubAPI(pageSize: 3, totalPages: 3)
        let vm = GenreMoviesViewModel(genreId: 28, api: stub)

        await vm.loadFirstPage()
        XCTAssertEqual(vm.accumulated.count, 3)

        stub.shouldFailNextCall = true
        await vm.loadMore()

        guard case .success = vm.state else {
            XCTFail("State should remain .success after pagination error"); return
        }
        XCTAssertEqual(vm.accumulated.count, 3)
    }
}

@MainActor
private final class MultiPageStubAPI: MoviesAPI {
    let pageSize: Int
    let totalPages: Int
    var shouldFailNextCall = false
    private(set) var fetchCount = 0

    init(pageSize: Int, totalPages: Int) {
        self.pageSize = pageSize
        self.totalPages = totalPages
    }

    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie> {
        fetchCount += 1
        if shouldFailNextCall {
            shouldFailNextCall = false
            throw AppError.network(URLError(.notConnectedToInternet))
        }
        let items = (0..<pageSize).map { idx in
            Movie(
                id: page * 100 + idx,
                title: "Movie \(page).\(idx)",
                originalTitle: nil,
                overview: "",
                posterURL: nil,
                backdropURL: nil,
                releaseDate: nil,
                releaseYear: nil,
                rating: 0,
                voteCount: 0,
                genreIds: [genreId],
                originalLanguage: nil
            )
        }
        return PaginatedPage(
            page: page,
            totalPages: totalPages,
            totalResults: pageSize * totalPages,
            items: items
        )
    }

    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie> {
        throw AppError.unknown
    }
    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func search(query: String, page: Int) async throws -> PaginatedPage<Movie> { throw AppError.unknown }
    func fetchMovie(id: Int) async throws -> MovieDetail { throw AppError.unknown }
    func fetchGenres() async throws -> [Genre] { throw AppError.unknown }
}
