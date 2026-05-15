import XCTest
import SwiftUI
import SnapshotTesting
@testable import CineBoard

/// The full detail screen, rendered against `MockFixtures.detailFixtures[1003]`
/// (Interstellar). The view itself fetches from a repository, so we feed it a
/// repository wired to a zero-latency mock that returns the prebuilt detail.
final class MovieDetailSnapshotTests: XCTestCase {

    @MainActor
    func testMovieDetailView_light() async {
        let view = await prepared(traits: .light)
        assertSnapshot(of: view, as: .image(on: .iPhone13))
    }

    @MainActor
    func testMovieDetailView_dark() async {
        let view = await prepared(traits: .dark)
        assertSnapshot(of: view, as: .image(on: .iPhone13))
    }

    @MainActor
    private func prepared(traits: UIUserInterfaceStyle) async -> UIViewController {
        let mock = MockMoviesAPI()
        mock.artificialLatencyNanos = 0
        let repository = MoviesRepository(api: mock)
        // Pre-warm cache so the view renders the success state synchronously.
        _ = try? await repository.movie(id: 1003)

        let host = UIHostingController(
            rootView: NavigationStack {
                MovieDetailView(movieId: 1003)
                    .environmentObject(repository)
            }
            .modelContainer(for: [WatchlistItem.self, UserReview.self], inMemory: true)
        )
        host.overrideUserInterfaceStyle = traits
        // Allow @StateObject + .task hook to settle.
        try? await Task.sleep(nanoseconds: 250_000_000)
        return host
    }
}
