import Foundation
import Combine

/// In-memory cache for genres + per-id movie details.
@MainActor
final class MoviesRepository: ObservableObject {
    private let api: MoviesAPI

    @Published private(set) var genres: [Genre] = []
    private var detailCache: [Int: MovieDetail] = [:]

    init(api: MoviesAPI) {
        self.api = api
    }

    func loadGenresIfNeeded() async throws {
        guard genres.isEmpty else { return }
        genres = try await api.fetchGenres()
    }

    func movie(id: Int, force: Bool = false) async throws -> MovieDetail {
        if !force, let cached = detailCache[id] { return cached }
        let detail = try await api.fetchMovie(id: id)
        detailCache[id] = detail
        return detail
    }

    /// Test-only count of cached entries.
    var cachedDetailCount: Int { detailCache.count }
}
