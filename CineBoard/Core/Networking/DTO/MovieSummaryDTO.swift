import Foundation

struct MovieSummaryDTO: Decodable {
    let id: Int
    let title: String
    let originalTitle: String?
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let releaseDate: String?
    let voteAverage: Double
    let voteCount: Int
    let popularity: Double
    let genreIds: [Int]
    let originalLanguage: String?
    let adult: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, overview, popularity, adult
        case originalTitle = "original_title"
        case posterURL = "poster_url"
        case backdropURL = "backdrop_url"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIds = "genre_ids"
        case originalLanguage = "original_language"
    }
}
