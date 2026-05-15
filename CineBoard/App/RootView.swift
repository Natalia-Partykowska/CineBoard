import SwiftUI

struct RootView: View {
    @EnvironmentObject private var repository: MoviesRepository

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(api: repository.api)
                    .navigationDestination(for: MovieRoute.self) { route in
                        MovieDetailView(movieId: route.id)
                    }
            }
            .tabItem { Label(L.tabHome, systemImage: "house.fill") }
            .accessibilityIdentifier("tab.home")

            NavigationStack {
                SearchView(api: repository.api)
                    .navigationDestination(for: MovieRoute.self) { route in
                        MovieDetailView(movieId: route.id)
                    }
            }
            .tabItem { Label(L.tabSearch, systemImage: "magnifyingglass") }
            .accessibilityIdentifier("tab.search")

            NavigationStack {
                GenresView(repository: repository)
                    .navigationDestination(for: GenreRoute.self) { route in
                        GenreMoviesView(genreId: route.id,
                                        genreName: route.name,
                                        api: repository.api)
                    }
                    .navigationDestination(for: MovieRoute.self) { route in
                        MovieDetailView(movieId: route.id)
                    }
            }
            .tabItem { Label(L.tabGenres, systemImage: "square.grid.2x2.fill") }
            .accessibilityIdentifier("tab.genres")

            NavigationStack {
                WatchlistView()
                    .navigationDestination(for: MovieRoute.self) { route in
                        MovieDetailView(movieId: route.id)
                    }
            }
            .tabItem { Label(L.tabWatchlist, systemImage: "heart.fill") }
            .accessibilityIdentifier("tab.watchlist")
        }
    }
}
