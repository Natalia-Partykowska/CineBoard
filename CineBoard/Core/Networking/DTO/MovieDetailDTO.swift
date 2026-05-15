import Foundation

struct MovieDetailDTO: Decodable {
    let id: Int
    let imdbId: String?
    let title: String
    let originalTitle: String?
    let tagline: String?
    let overview: String
    let status: String?
    let releaseDate: String?
    let runtimeMinutes: Int?
    let originalLanguage: String?
    let spokenLanguages: [String]
    let productionCountries: [String]
    let posterURL: URL?
    let backdropURL: URL?
    let voteAverage: Double
    let voteCount: Int
    let popularity: Double
    let budget: Int?
    let revenue: Int?
    let homepage: URL?
    let adult: Bool
    let genres: [GenreDTO]
    let cast: [CastMemberDTO]
    let videos: [VideoDTO]
    let watchProviders: WatchProvidersDTO?

    enum CodingKeys: String, CodingKey {
        case id, title, tagline, overview, status, genres, cast, videos
        case budget, revenue, homepage, adult, popularity
        case imdbId = "imdb_id"
        case originalTitle = "original_title"
        case releaseDate = "release_date"
        case runtimeMinutes = "runtime_minutes"
        case originalLanguage = "original_language"
        case spokenLanguages = "spoken_languages"
        case productionCountries = "production_countries"
        case posterURL = "poster_url"
        case backdropURL = "backdrop_url"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case watchProviders = "watch_providers"
    }
}
