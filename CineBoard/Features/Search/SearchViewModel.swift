import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var results: LoadingState<[Movie]> = .idle

    private let api: MoviesAPI
    private var cancellables = Set<AnyCancellable>()
    private var currentSearchID: Int = 0

    init(api: MoviesAPI, debounceMillis: Int = 300) {
        self.api = api

        $query
            .debounce(for: .milliseconds(debounceMillis), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                Task { await self?.performSearch() }
            }
            .store(in: &cancellables)
    }

    func performSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            results = .idle
            return
        }

        currentSearchID &+= 1
        let id = currentSearchID
        results = .loading

        do {
            let page = try await api.search(query: trimmed, page: 1)
            guard id == currentSearchID else { return }
            results = .success(page.items)
        } catch let error as AppError {
            guard id == currentSearchID else { return }
            results = .failure(error)
        } catch {
            guard id == currentSearchID else { return }
            results = .failure(.unknown)
        }
    }

    func retry() async {
        await performSearch()
    }
}
