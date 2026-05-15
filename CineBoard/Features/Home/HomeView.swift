import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel
    @EnvironmentObject private var theme: ThemeManager
    @State private var hasLoaded = false
    @State private var showingSettings = false

    init(api: MoviesAPI) {
        _viewModel = StateObject(wrappedValue: HomeViewModel(api: api))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                section(title: L.sectionTrending, state: viewModel.trending)
                section(title: L.sectionPopular, state: viewModel.popular)
                section(title: L.sectionUpcoming, state: viewModel.upcoming)
                section(title: L.sectionTopRated, state: viewModel.topRated)
            }
            .padding(.vertical)
        }
        .navigationTitle(L.tabHome)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: theme.theme.systemImage)
                }
                .accessibilityIdentifier("home.settings")
                .accessibilityLabel("Ustawienia")
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .environmentObject(theme)
        }
        .refreshable {
            await viewModel.loadAll()
        }
        .task {
            guard !hasLoaded else { return }
            hasLoaded = true
            await viewModel.loadAll()
        }
    }

    @ViewBuilder
    private func section(title: String, state: LoadingState<[Movie]>) -> some View {
        switch state {
        case .idle, .loading:
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.title3.weight(.bold)).padding(.horizontal)
                PosterSkeletonRow(count: 5)
            }
        case .failure(let error):
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.title3.weight(.bold)).padding(.horizontal)
                ErrorStateView(error: error, retry: { await viewModel.retryFailed() })
                    .frame(height: 200)
            }
        case .success(let movies) where movies.isEmpty:
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.title3.weight(.bold)).padding(.horizontal)
                EmptyStateView(systemImage: "film", message: L.stateEmptyResults)
                    .frame(height: 200)
            }
        case .success(let movies):
            MoviePosterRow(title: title, movies: movies)
        }
    }
}

#Preview {
    NavigationStack {
        HomeView(api: MockMoviesAPI())
            .environmentObject(ThemeManager())
    }
}
