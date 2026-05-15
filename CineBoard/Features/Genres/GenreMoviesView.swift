import SwiftUI

struct GenreMoviesView: View {
    @StateObject private var viewModel: GenreMoviesViewModel
    let genreName: String
    @State private var hasLoaded = false

    init(genreId: Int, genreName: String, api: MoviesAPI) {
        _viewModel = StateObject(wrappedValue: GenreMoviesViewModel(
            genreId: genreId, sortBy: .popularityDesc, api: api
        ))
        self.genreName = genreName
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                LoadingStateView()
            case .failure(let error):
                ErrorStateView(error: error, retry: { await viewModel.retry() })
            case .success(let page) where page.items.isEmpty && viewModel.accumulated.isEmpty:
                EmptyStateView(systemImage: "film", message: L.stateEmptyResults)
            case .success:
                List {
                    ForEach(viewModel.accumulated) { movie in
                        NavigationLink(value: MovieRoute(id: movie.id)) {
                            MovieRowItem(movie: movie)
                        }
                        .onAppear {
                            if movie.id == viewModel.accumulated.last?.id {
                                Task { await viewModel.loadMore() }
                            }
                        }
                    }
                    if viewModel.isLoadingNextPage {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(genreName)
        .refreshable {
            await viewModel.loadFirstPage()
        }
        .task {
            guard !hasLoaded else { return }
            hasLoaded = true
            await viewModel.loadFirstPage()
        }
    }
}

#Preview {
    NavigationStack {
        GenreMoviesView(genreId: 28, genreName: "Akcja", api: MockMoviesAPI())
    }
}
