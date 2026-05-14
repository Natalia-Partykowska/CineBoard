import Foundation

/// Fixture-backed `MoviesAPI` for development and tests.
final class MockMoviesAPI: MoviesAPI {
    /// Flip to `true` to make every call throw `.network`.
    var shouldFail: Bool = false

    /// 200 ms artificial latency so loading states are observable. Tests usually zero this.
    var artificialLatencyNanos: UInt64 = 200_000_000

    init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
    }

    // MoviesAPI

    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie> {
        try await preflight()
        return paginate(MockFixtures.movies, page: page)
    }

    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie> {
        try await preflight()
        let sorted = MockFixtures.movies.sorted { $0.rating > $1.rating }
        return paginate(sorted, page: page)
    }

    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie> {
        try await preflight()
        let now = Date()
        let upcoming = MockFixtures.movies.filter { ($0.releaseDate ?? .distantPast) >= now }
        // If every fixture is in the past, fall back to the 6 newest.
        let slice = upcoming.isEmpty
            ? Array(MockFixtures.movies.sorted { ($0.releaseDate ?? .distantPast) > ($1.releaseDate ?? .distantPast) }.prefix(6))
            : upcoming
        return paginate(slice, page: page)
    }

    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie> {
        try await preflight()
        let sorted = MockFixtures.movies.sorted { $0.rating > $1.rating }
        return paginate(sorted, page: page)
    }

    func search(query: String, page: Int) async throws -> PaginatedPage<Movie> {
        try await preflight()
        let trimmed = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !trimmed.isEmpty else {
            return PaginatedPage(page: page, totalPages: 0, totalResults: 0, items: [])
        }
        let hits = MockFixtures.movies.filter { movie in
            movie.title.lowercased().contains(trimmed)
                || (movie.originalTitle?.lowercased().contains(trimmed) ?? false)
        }
        return paginate(hits, page: page)
    }

    func fetchMovie(id: Int) async throws -> MovieDetail {
        try await preflight()
        if let prebuilt = MockFixtures.detailFixtures[id] {
            return prebuilt
        }
        // Synthesize a detail for any other known summary id, so list cells always
        // navigate to a populated screen.
        guard let summary = MockFixtures.movies.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return MockFixtures.synthesizeDetail(from: summary)
    }

    func fetchGenres() async throws -> [Genre] {
        try await preflight()
        return MockFixtures.genres
    }

    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie> {
        try await preflight()
        let filtered = MockFixtures.movies.filter { $0.genreIds.contains(genreId) }
        let sorted: [Movie]
        switch sortBy {
        case .popularityDesc:
            sorted = filtered.sorted { $0.voteCount > $1.voteCount }
        case .voteAverageDesc:
            sorted = filtered.sorted { $0.rating > $1.rating }
        case .releaseDateDesc:
            sorted = filtered.sorted {
                ($0.releaseDate ?? .distantPast) > ($1.releaseDate ?? .distantPast)
            }
        }
        return paginate(sorted, page: page)
    }

    // Helpers

    private func preflight() async throws {
        if artificialLatencyNanos > 0 {
            try? await Task.sleep(nanoseconds: artificialLatencyNanos)
        }
        if shouldFail {
            throw AppError.network(URLError(.notConnectedToInternet))
        }
    }

    private func paginate(_ items: [Movie], page: Int) -> PaginatedPage<Movie> {
        PaginatedPage(
            page: max(page, 1),
            totalPages: items.isEmpty ? 0 : 1,
            totalResults: items.count,
            items: items
        )
    }
}
