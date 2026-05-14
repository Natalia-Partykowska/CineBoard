import Foundation
import SwiftData

@Model
final class UserReview {
    @Attribute(.unique) var movieId: Int
    var movieTitle: String
    var stars: Int            // 1...5
    var text: String
    var createdAt: Date
    var updatedAt: Date

    init(
        movieId: Int,
        movieTitle: String,
        stars: Int,
        text: String,
        createdAt: Date = .now
    ) {
        self.movieId = movieId
        self.movieTitle = movieTitle
        self.stars = stars
        self.text = text
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}
