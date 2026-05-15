import SwiftUI

struct GenresView: View {
    @StateObject private var viewModel: GenresViewModel
    @State private var hasLoaded = false

    init(repository: MoviesRepository) {
        _viewModel = StateObject(wrappedValue: GenresViewModel(repository: repository))
    }

    private let columns = [GridItem(.flexible(), spacing: 12),
                           GridItem(.flexible(), spacing: 12)]

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                LoadingStateView()
            case .failure(let error):
                ErrorStateView(error: error, retry: { await viewModel.retry() })
            case .success(let genres):
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(genres) { genre in
                            NavigationLink(value: GenreRoute(id: genre.id, name: genre.name)) {
                                GenreCard(genre: genre)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(L.tabGenres)
        .task {
            guard !hasLoaded else { return }
            hasLoaded = true
            await viewModel.load()
        }
    }
}

private struct GenreCard: View {
    let genre: Genre

    private var tint: Color {
        Color(hue: Double(genre.id % 19) / 19.0, saturation: 0.55, brightness: 0.85)
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [tint, tint.opacity(0.6)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .aspectRatio(1.5, contentMode: .fit)

            Text(genre.name)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .padding(12)
        }
    }
}

#Preview {
    NavigationStack {
        GenresView(repository: MoviesRepository(api: MockMoviesAPI()))
    }
}
