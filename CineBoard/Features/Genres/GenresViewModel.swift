import Foundation

@MainActor
final class GenresViewModel: ObservableObject {
    @Published private(set) var state: LoadingState<[Genre]> = .idle

    private let repository: MoviesRepository

    init(repository: MoviesRepository) {
        self.repository = repository
    }

    func load() async {
        if case .success = state { return }
        state = .loading
        do {
            try await repository.loadGenresIfNeeded()
            state = .success(repository.genres)
        } catch let error as AppError {
            state = .failure(error)
        } catch {
            state = .failure(.unknown)
        }
    }

    func retry() async {
        state = .loading
        do {
            try await repository.loadGenresIfNeeded()
            state = .success(repository.genres)
        } catch let error as AppError {
            state = .failure(error)
        } catch {
            state = .failure(.unknown)
        }
    }
}
