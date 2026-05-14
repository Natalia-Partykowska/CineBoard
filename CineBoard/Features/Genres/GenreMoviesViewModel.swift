import Foundation

@MainActor
final class GenreMoviesViewModel: ObservableObject {
    @Published private(set) var state: LoadingState<PaginatedPage<Movie>> = .idle
    @Published private(set) var accumulated: [Movie] = []
    @Published private(set) var isLoadingNextPage: Bool = false

    let genreId: Int
    let sortBy: GenreSort
    private let api: MoviesAPI
    private var nextPageToFetch: Int = 1

    init(genreId: Int, sortBy: GenreSort = .popularityDesc, api: MoviesAPI) {
        self.genreId = genreId
        self.sortBy = sortBy
        self.api = api
    }

    func loadFirstPage() async {
        accumulated = []
        nextPageToFetch = 1
        state = .loading
        do {
            let page = try await api.fetchMovies(genreId: genreId, sortBy: sortBy, page: 1)
            accumulated = page.items
            nextPageToFetch = page.nextPage ?? 0
            state = .success(page)
        } catch let error as AppError {
            state = .failure(error)
        } catch {
            state = .failure(.unknown)
        }
    }

    func loadMore() async {
        guard !isLoadingNextPage else { return }
        guard case .success(let current) = state, current.hasMorePages else { return }

        isLoadingNextPage = true
        defer { isLoadingNextPage = false }

        do {
            let page = try await api.fetchMovies(
                genreId: genreId, sortBy: sortBy, page: nextPageToFetch
            )
            accumulated.append(contentsOf: page.items)
            nextPageToFetch = page.nextPage ?? 0
            state = .success(page)
        } catch {
            // Pagination failure keeps the previous .success — the view can
            // show a small "couldn't load more" indicator inline if it wants.
        }
    }

    func retry() async {
        await loadFirstPage()
    }
}
