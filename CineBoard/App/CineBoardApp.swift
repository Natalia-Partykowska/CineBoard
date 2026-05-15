import SwiftUI
import SwiftData

@main
struct CineBoardApp: App {
    @StateObject private var repository = MoviesRepository(api: APIClient())

    var body: some Scene {
        WindowGroup {
            Text("CineBoard")
                .environmentObject(repository)
        }
        .modelContainer(for: [WatchlistItem.self, UserReview.self])
    }
}
