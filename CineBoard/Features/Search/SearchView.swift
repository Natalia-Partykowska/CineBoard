import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel: SearchViewModel
    @EnvironmentObject private var repository: MoviesRepository

    init(api: MoviesAPI) {
        _viewModel = StateObject(wrappedValue: SearchViewModel(api: api))
    }

    var body: some View {
        Group {
            switch viewModel.results {
            case .idle:
                EmptyStateView(systemImage: "magnifyingglass", message: L.stateEmptySearch)
            case .loading:
                LoadingStateView()
            case .failure(let error):
                ErrorStateView(error: error, retry: { await viewModel.retry() })
            case .success(let movies) where movies.isEmpty:
                EmptyStateView(systemImage: "film", message: L.stateEmptyResults)
            case .success(let movies):
                List {
                    ForEach(movies) { movie in
                        NavigationLink(value: MovieRoute(id: movie.id)) {
                            MovieRowItem(movie: movie, genres: repository.genres)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(L.tabSearch)
        .searchable(text: $viewModel.query, prompt: L.searchPlaceholder)
        .task {
            try? await repository.loadGenresIfNeeded()
        }
    }
}

#Preview {
    NavigationStack {
        SearchView(api: MockMoviesAPI())
            .environmentObject(MoviesRepository(api: MockMoviesAPI()))
    }
}
