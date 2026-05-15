import XCTest
import SwiftUI
import SnapshotTesting
@testable import CineBoard

/// Pinned to iPhone 13 so reference images render the same on any teammate's
/// machine regardless of the host simulator selection.
final class ComponentSnapshotTests: XCTestCase {

    override func setUp() {
        super.setUp()
        // Flip to `true` once, run, commit reference images, flip back to false.
        isRecording = false
    }

    // MARK: - MovieCard

    func testMovieCardWithPoster_light() {
        let view = MovieCard(movie: MockFixtures.movies[0])
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    func testMovieCardWithPoster_dark() {
        let view = MovieCard(movie: MockFixtures.movies[0])
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .dark), as: .image(on: .iPhone13))
    }

    func testMovieCardWithoutPoster() {
        // movies[11] = "Once Upon a Time in the West" — posterURL is nil.
        let view = MovieCard(movie: MockFixtures.movies[11])
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    // MARK: - MovieRowItem

    func testMovieRowItem() {
        let view = MovieRowItem(movie: MockFixtures.movies[0],
                                genres: MockFixtures.genres)
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    // MARK: - RatingStarsView

    func testRatingStars_zero() {
        let view = RatingStarsView(stars: .constant(0))
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    func testRatingStars_three() {
        let view = RatingStarsView(stars: .constant(3))
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    func testRatingStars_five() {
        let view = RatingStarsView(stars: .constant(5))
            .padding()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    // MARK: - State views

    func testLoadingStateView() {
        let view = LoadingStateView()
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    func testErrorStateView_network() {
        let view = ErrorStateView(error: .network(URLError(.notConnectedToInternet)),
                                  retry: { })
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    func testErrorStateView_dark() {
        let view = ErrorStateView(error: .network(URLError(.notConnectedToInternet)),
                                  retry: { })
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .dark), as: .image(on: .iPhone13))
    }

    func testEmptyStateView_search() {
        let view = EmptyStateView(systemImage: "magnifyingglass",
                                  message: L.stateEmptySearch)
            .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    // MARK: - GenreChipView

    func testGenreChipView() {
        let view = HStack {
            GenreChipView(genre: Genre(id: 28, name: "Akcja"))
            GenreChipView(genre: Genre(id: 878, name: "Sci-Fi"))
        }
        .padding()
        .background(Color(.systemBackground))
        assertSnapshot(of: hosted(view, traits: .light), as: .image(on: .iPhone13))
    }

    // MARK: - Helpers

    private func hosted<V: View>(_ view: V, traits: UIUserInterfaceStyle) -> UIViewController {
        let host = UIHostingController(rootView: view)
        host.overrideUserInterfaceStyle = traits
        return host
    }
}
