import Foundation

struct Movie: Identifiable, Hashable {
    let id: Int                  // TMDB ID
    let title: String
    let originalTitle: String?
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let releaseDate: Date?
    let releaseYear: Int?
    let rating: Double           // 0...10
    let voteCount: Int
    let genreIds: [Int]
    let originalLanguage: String?
}
