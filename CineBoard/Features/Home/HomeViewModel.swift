import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var trending: LoadingState<[Movie]> = .idle
    @Published private(set) var popular: LoadingState<[Movie]> = .idle
    @Published private(set) var upcoming: LoadingState<[Movie]> = .idle
    @Published private(set) var topRated: LoadingState<[Movie]> = .idle

    private let api: MoviesAPI

    init(api: MoviesAPI) {
        self.api = api
    }

    func loadAll() async {
        trending = .loading
        popular = .loading
        upcoming = .loading
        topRated = .loading

        async let trendingResult  = Self.sectionResult { try await self.api.fetchTrending(window: .week, page: 1) }
        async let popularResult   = Self.sectionResult { try await self.api.fetchPopular(page: 1) }
        async let upcomingResult  = Self.sectionResult { try await self.api.fetchUpcoming(page: 1) }
        async let topRatedResult  = Self.sectionResult { try await self.api.fetchTopRated(page: 1) }

        trending = await trendingResult
        popular = await popularResult
        upcoming = await upcomingResult
        topRated = await topRatedResult
    }

    func retryFailed() async {
        let trendingIsFailed = isFailure(trending)
        let popularIsFailed = isFailure(popular)
        let upcomingIsFailed = isFailure(upcoming)
        let topRatedIsFailed = isFailure(topRated)

        if trendingIsFailed { trending = .loading }
        if popularIsFailed { popular = .loading }
        if upcomingIsFailed { upcoming = .loading }
        if topRatedIsFailed { topRated = .loading }

        async let trendingResult: LoadingState<[Movie]>? = trendingIsFailed
            ? await Self.sectionResult { try await self.api.fetchTrending(window: .week, page: 1) }
            : nil
        async let popularResult: LoadingState<[Movie]>? = popularIsFailed
            ? await Self.sectionResult { try await self.api.fetchPopular(page: 1) }
            : nil
        async let upcomingResult: LoadingState<[Movie]>? = upcomingIsFailed
            ? await Self.sectionResult { try await self.api.fetchUpcoming(page: 1) }
            : nil
        async let topRatedResult: LoadingState<[Movie]>? = topRatedIsFailed
            ? await Self.sectionResult { try await self.api.fetchTopRated(page: 1) }
            : nil

        if let new = await trendingResult { trending = new }
        if let new = await popularResult { popular = new }
        if let new = await upcomingResult { upcoming = new }
        if let new = await topRatedResult { topRated = new }
    }

    private func isFailure(_ state: LoadingState<[Movie]>) -> Bool {
        if case .failure = state { return true }
        return false
    }

    private static func sectionResult(_ fetch: () async throws -> PaginatedPage<Movie>) async -> LoadingState<[Movie]> {
        do {
            let page = try await fetch()
            return .success(page.items)
        } catch let error as AppError {
            return .failure(error)
        } catch {
            return .failure(.unknown)
        }
    }
}
