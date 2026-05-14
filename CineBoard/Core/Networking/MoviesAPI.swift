import Foundation

protocol MoviesAPI {
    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie>
    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie>
    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie>
    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie>
    func search(query: String, page: Int) async throws -> PaginatedPage<Movie>
    func fetchMovie(id: Int) async throws -> MovieDetail
    func fetchGenres() async throws -> [Genre]
    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie>
}

enum TimeWindow: String {
    case day
    case week
}

enum GenreSort: String {
    case popularityDesc = "popularity.desc"
    case voteAverageDesc = "vote_average.desc"
    case releaseDateDesc = "primary_release_date.desc"
}
