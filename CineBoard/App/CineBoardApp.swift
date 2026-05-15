import SwiftUI
import SwiftData

@main
struct CineBoardApp: App {
    @StateObject private var repository = MoviesRepository(api: APIClient())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(repository)
                .environmentObject(theme)
                .preferredColorScheme(theme.theme.colorScheme)
        }
        .modelContainer(for: [WatchlistItem.self, UserReview.self])
    }
}
