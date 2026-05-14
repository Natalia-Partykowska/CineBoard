import SwiftUI
import SwiftData

@main
struct CineBoardApp: App {
    var body: some Scene {
        WindowGroup {
            Text("CineBoard")
        }
        .modelContainer(for: [WatchlistItem.self, UserReview.self])
    }
}
