import Foundation

struct MovieDetail: Identifiable, Hashable {
    let id: Int
    let title: String
    let originalTitle: String?
    let tagline: String?
    let overview: String
    let status: MovieStatus
    let releaseDate: Date?
    let releaseYear: Int?
    let runtime: Duration?
    let runtimeMinutes: Int?
    let originalLanguage: String?
    let posterURL: URL?
    let backdropURL: URL?
    let rating: Double
    let voteCount: Int
    let homepage: URL?
    let imdbId: String?
    let genres: [Genre]
    let cast: [CastMember]
    let trailer: Trailer?           // first official YouTube trailer, if any
    let allTrailers: [Trailer]
    let watchAvailability: WatchAvailability?
}
