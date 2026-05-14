import Foundation
import SwiftData

@MainActor
final class ReviewViewModel: ObservableObject {
    @Published var stars: Int = 0
    @Published var text: String = ""
    @Published private(set) var hasExisting: Bool = false

    let movieId: Int
    let movieTitle: String
    private let modelContext: ModelContext

    init(movieId: Int, movieTitle: String, modelContext: ModelContext) {
        self.movieId = movieId
        self.movieTitle = movieTitle
        self.modelContext = modelContext
        loadExisting()
    }

    private func loadExisting() {
        let id = movieId
        var descriptor = FetchDescriptor<UserReview>(
            predicate: #Predicate { $0.movieId == id }
        )
        descriptor.fetchLimit = 1
        guard let existing = try? modelContext.fetch(descriptor).first else {
            return
        }
        stars = existing.stars
        text = existing.text
        hasExisting = true
    }

    func save() {
        let id = movieId
        var descriptor = FetchDescriptor<UserReview>(
            predicate: #Predicate { $0.movieId == id }
        )
        descriptor.fetchLimit = 1

        if let existing = try? modelContext.fetch(descriptor).first {
            existing.stars = stars
            existing.text = text
            existing.updatedAt = .now
        } else {
            let review = UserReview(
                movieId: movieId,
                movieTitle: movieTitle,
                stars: stars,
                text: text
            )
            modelContext.insert(review)
        }

        try? modelContext.save()
        hasExisting = true
    }

    var canSave: Bool { stars > 0 }
}
