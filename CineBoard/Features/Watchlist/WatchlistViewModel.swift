import Foundation
import SwiftData

@MainActor
final class WatchlistViewModel: ObservableObject {

    func add(_ movie: Movie, modelContext: ModelContext) {
        if contains(movieId: movie.id, in: modelContext) { return }

        let item = WatchlistItem(
            movieId: movie.id,
            title: movie.title,
            posterURL: movie.posterURL,
            releaseYear: movie.releaseYear,
            rating: movie.rating
        )
        modelContext.insert(item)
        try? modelContext.save()
    }

    func remove(_ item: WatchlistItem, modelContext: ModelContext) {
        modelContext.delete(item)
        try? modelContext.save()
    }

    func remove(movieId: Int, modelContext: ModelContext) {
        let id = movieId
        var descriptor = FetchDescriptor<WatchlistItem>(
            predicate: #Predicate { $0.movieId == id }
        )
        descriptor.fetchLimit = 1
        if let row = (try? modelContext.fetch(descriptor))?.first {
            modelContext.delete(row)
            try? modelContext.save()
        }
    }

    func contains(movieId: Int, in modelContext: ModelContext) -> Bool {
        let id = movieId
        var descriptor = FetchDescriptor<WatchlistItem>(
            predicate: #Predicate { $0.movieId == id }
        )
        descriptor.fetchLimit = 1
        return ((try? modelContext.fetchCount(descriptor)) ?? 0) > 0
    }

    func toggle(_ movie: Movie, modelContext: ModelContext) {
        if contains(movieId: movie.id, in: modelContext) {
            remove(movieId: movie.id, modelContext: modelContext)
        } else {
            add(movie, modelContext: modelContext)
        }
    }
}
