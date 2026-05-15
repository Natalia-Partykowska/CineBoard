import SwiftUI
import SwiftData

struct MovieDetailView: View {
    @EnvironmentObject private var repository: MoviesRepository
    let movieId: Int

    var body: some View {
        MovieDetailContent(movieId: movieId, repository: repository)
    }
}

private struct MovieDetailContent: View {
    @StateObject private var viewModel: MovieDetailViewModel
    @StateObject private var watchlistVM = WatchlistViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var showingTrailer = false
    @State private var showingReview = false
    @State private var hasLoaded = false

    init(movieId: Int, repository: MoviesRepository) {
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(
            movieId: movieId,
            repository: repository
        ))
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                LoadingStateView()
            case .failure(.notFound):
                EmptyStateView(systemImage: "film.stack", message: L.errorNotFound)
            case .failure(let error):
                ErrorStateView(error: error, retry: { await viewModel.retry() })
            case .success(let detail):
                content(for: detail)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if case .success(let detail) = viewModel.state {
                ToolbarItem(placement: .topBarTrailing) {
                    WatchlistToggleButton(
                        movieId: detail.id,
                        makeMovie: { makeMovie(from: detail) },
                        watchlistVM: watchlistVM,
                        modelContext: modelContext
                    )
                }
            }
        }
        .task {
            guard !hasLoaded else { return }
            hasLoaded = true
            await viewModel.load()
        }
    }

    @ViewBuilder
    private func content(for detail: MovieDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header(for: detail)

                if let trailer = detail.trailer {
                    Button {
                        showingTrailer = true
                    } label: {
                        Label(L.detailWatchTrailer, systemImage: "play.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal)
                    .accessibilityIdentifier("detail.watchTrailer")
                    .sheet(isPresented: $showingTrailer) {
                        TrailerPlayerView(trailer: trailer)
                    }
                }

                if !detail.overview.isEmpty {
                    sectionBlock(title: L.detailOverview) {
                        Text(detail.overview).font(.body)
                    }
                }

                if !detail.cast.isEmpty {
                    castSection(detail.cast)
                }

                wheresToWatchSection(detail.watchAvailability)

                yourRatingSection(for: detail)

                Spacer(minLength: 24)
            }
            .padding(.vertical)
        }
        .navigationTitle(detail.title)
        .sheet(isPresented: $showingReview) {
            ReviewView(
                movieId: detail.id,
                movieTitle: detail.title,
                posterURL: detail.posterURL,
                modelContext: modelContext
            )
        }
    }

    @ViewBuilder
    private func header(for detail: MovieDetail) -> some View {
        ZStack(alignment: .bottomLeading) {
            RemoteImage(url: detail.backdropURL)
                .frame(height: 220)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.0), .black.opacity(0.6)],
                        startPoint: .top, endPoint: .bottom
                    )
                )

            HStack(alignment: .bottom, spacing: 12) {
                RemoteImage(url: detail.posterURL)
                    .frame(width: 100, height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color.white.opacity(0.4), lineWidth: 1))
                    .shadow(radius: 4, y: 2)

                VStack(alignment: .leading, spacing: 4) {
                    Text(detail.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    if let year = detail.releaseYear {
                        Text(String(year))
                            .foregroundStyle(.white.opacity(0.85))
                            .font(.subheadline)
                    }
                    RatingStarsView(value: detail.rating, size: 14)
                }
                .padding(.bottom, 8)

                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom, -40)
        }
        .padding(.bottom, 40)

        if !detail.genres.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(detail.genres) { GenreChipView(genre: $0) }
                }
                .padding(.horizontal)
            }
        }
    }

    @ViewBuilder
    private func castSection(_ cast: [CastMember]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L.detailCast).font(.title3.weight(.bold)).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(cast) { CastMemberView(member: $0) }
                }
                .padding(.horizontal)
            }
        }
    }

    @ViewBuilder
    private func wheresToWatchSection(_ availability: WatchAvailability?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L.detailWhereToWatch).font(.title3.weight(.bold)).padding(.horizontal)
            if let availability, availability.hasAny {
                VStack(alignment: .leading, spacing: 12) {
                    providerRow(label: L.detailStreaming, providers: availability.streaming)
                    providerRow(label: L.detailRent, providers: availability.rent)
                    providerRow(label: L.detailBuy, providers: availability.buy)
                }
                .padding(.horizontal)
            } else {
                Text(L.stateEmptyProviders)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
        }
    }

    @ViewBuilder
    private func providerRow(label: String, providers: [WatchProvider]) -> some View {
        if !providers.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(label).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(providers) { StreamingProviderChipView(provider: $0) }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func yourRatingSection(for detail: MovieDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L.detailYourRating).font(.title3.weight(.bold))
            UserReviewSummary(movieId: detail.id)
            Button {
                showingReview = true
            } label: {
                Label(L.detailWriteReview, systemImage: "square.and.pencil")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.secondary.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
            }
            .accessibilityIdentifier("detail.writeReview")
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }

    private func makeMovie(from detail: MovieDetail) -> Movie {
        Movie(
            id: detail.id,
            title: detail.title,
            originalTitle: detail.originalTitle,
            overview: detail.overview,
            posterURL: detail.posterURL,
            backdropURL: detail.backdropURL,
            releaseDate: detail.releaseDate,
            releaseYear: detail.releaseYear,
            rating: detail.rating,
            voteCount: detail.voteCount,
            genreIds: detail.genres.map(\.id),
            originalLanguage: detail.originalLanguage
        )
    }

    @ViewBuilder
    private func sectionBlock<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.title3.weight(.bold))
            content()
        }
        .padding(.horizontal)
    }
}

private struct WatchlistToggleButton: View {
    let movieId: Int
    let makeMovie: () -> Movie
    let watchlistVM: WatchlistViewModel
    let modelContext: ModelContext
    @Query private var items: [WatchlistItem]

    init(
        movieId: Int,
        makeMovie: @escaping () -> Movie,
        watchlistVM: WatchlistViewModel,
        modelContext: ModelContext
    ) {
        self.movieId = movieId
        self.makeMovie = makeMovie
        self.watchlistVM = watchlistVM
        self.modelContext = modelContext
        _items = Query(filter: #Predicate<WatchlistItem> { $0.movieId == movieId })
    }

    var body: some View {
        let inList = !items.isEmpty
        Button {
            watchlistVM.toggle(makeMovie(), modelContext: modelContext)
        } label: {
            Image(systemName: inList ? "heart.fill" : "heart")
                .foregroundStyle(inList ? Color.accentColor : .primary)
        }
        .accessibilityIdentifier("detail.watchlistToggle")
    }
}

private struct UserReviewSummary: View {
    let movieId: Int
    @Query private var reviews: [UserReview]

    init(movieId: Int) {
        self.movieId = movieId
        _reviews = Query(filter: #Predicate<UserReview> { $0.movieId == movieId })
    }

    var body: some View {
        if let review = reviews.first {
            VStack(alignment: .leading, spacing: 6) {
                RatingStarsView(stars: .constant(review.stars), readonly: true, size: 20)
                if !review.text.isEmpty {
                    Text(review.text)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
        } else {
            Text("Brak Twojej oceny.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        MovieDetailView(movieId: 1003)
            .environmentObject(MoviesRepository(api: MockMoviesAPI()))
    }
}
