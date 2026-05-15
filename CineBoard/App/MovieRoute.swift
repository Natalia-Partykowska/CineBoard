import Foundation

/// Shared push-destination used by every NavigationStack so a movie poster
/// in any tab navigates to the same detail screen.
struct MovieRoute: Hashable {
    let id: Int
}

/// Push-destination for the "movies in genre" screen used by the Genres tab.
struct GenreRoute: Hashable {
    let id: Int
    let name: String
}
