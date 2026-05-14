import Foundation
import SwiftData

@Model
final class WatchlistItem {
    @Attribute(.unique) var movieId: Int
    var title: String
    var posterURLString: String?
    var releaseYear: Int?
    var rating: Double
    var addedAt: Date

    init(
        movieId: Int,
        title: String,
        posterURL: URL?,
        releaseYear: Int?,
        rating: Double,
        addedAt: Date = .now
    ) {
        self.movieId = movieId
        self.title = title
        self.posterURLString = posterURL?.absoluteString
        self.releaseYear = releaseYear
        self.rating = rating
        self.addedAt = addedAt
    }

    var posterURL: URL? {
        posterURLString.flatMap(URL.init(string:))
    }
}
