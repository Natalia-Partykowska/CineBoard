import Foundation

@MainActor
final class MovieDetailViewModel: ObservableObject {
    @Published private(set) var state: LoadingState<MovieDetail> = .idle

    let movieId: Int
    private let repository: MoviesRepository

    init(movieId: Int, repository: MoviesRepository) {
        self.movieId = movieId
        self.repository = repository
    }

    func load() async {
        if case .loading = state { return }
        state = .loading

        do {
            let detail = try await repository.movie(id: movieId)
            state = .success(detail)
        } catch let error as AppError {
            state = .failure(error)
        } catch {
            state = .failure(.unknown)
        }
    }

    func retry() async {
        state = .loading
        do {
            let detail = try await repository.movie(id: movieId, force: true)
            state = .success(detail)
        } catch let error as AppError {
            state = .failure(error)
        } catch {
            state = .failure(.unknown)
        }
    }
}
