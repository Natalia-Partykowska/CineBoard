import Foundation
@testable import CineBoard

@MainActor
final class CountingMockAPI: MoviesAPI {
    private let underlying: MoviesAPI

    private(set) var fetchTrendingCalls = 0
    private(set) var fetchPopularCalls = 0
    private(set) var fetchUpcomingCalls = 0
    private(set) var fetchTopRatedCalls = 0
    private(set) var searchCalls = 0
    private(set) var fetchMovieCalls = 0
    private(set) var fetchGenresCalls = 0
    private(set) var fetchMoviesCalls = 0

    private(set) var lastSearchQuery: String?

    init(wrapping: MoviesAPI? = nil) {
        let inner = wrapping ?? {
            let m = MockMoviesAPI()
            m.artificialLatencyNanos = 0
            return m
        }()
        self.underlying = inner
    }

    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie> {
        fetchTrendingCalls += 1
        return try await underlying.fetchTrending(window: window, page: page)
    }

    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie> {
        fetchPopularCalls += 1
        return try await underlying.fetchPopular(page: page)
    }

    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie> {
        fetchUpcomingCalls += 1
        return try await underlying.fetchUpcoming(page: page)
    }

    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie> {
        fetchTopRatedCalls += 1
        return try await underlying.fetchTopRated(page: page)
    }

    func search(query: String, page: Int) async throws -> PaginatedPage<Movie> {
        searchCalls += 1
        lastSearchQuery = query
        return try await underlying.search(query: query, page: page)
    }

    func fetchMovie(id: Int) async throws -> MovieDetail {
        fetchMovieCalls += 1
        return try await underlying.fetchMovie(id: id)
    }

    func fetchGenres() async throws -> [Genre] {
        fetchGenresCalls += 1
        return try await underlying.fetchGenres()
    }

    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie> {
        fetchMoviesCalls += 1
        return try await underlying.fetchMovies(genreId: genreId, sortBy: sortBy, page: page)
    }
}
