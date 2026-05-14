import XCTest
import SwiftData
@testable import CineBoard

@MainActor
final class WatchlistStoreTests: XCTestCase {

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: WatchlistItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    func testAddInsertsRow() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movie = MockFixtures.movies[0]

        vm.add(movie, modelContext: ctx)

        let rows = try ctx.fetch(FetchDescriptor<WatchlistItem>())
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows.first?.movieId, movie.id)
        XCTAssertEqual(rows.first?.title, movie.title)
        XCTAssertEqual(rows.first?.releaseYear, movie.releaseYear)
        XCTAssertEqual(rows.first?.rating, movie.rating)
    }

    func testAddingSameMovieTwiceIsDeduplicated() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movie = MockFixtures.movies[0]

        vm.add(movie, modelContext: ctx)
        vm.add(movie, modelContext: ctx)
        vm.add(movie, modelContext: ctx)

        let rows = try ctx.fetch(FetchDescriptor<WatchlistItem>())
        XCTAssertEqual(rows.count, 1, "WatchlistItem.movieId is @Attribute(.unique)")
    }

    func testContainsReflectsPresence() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movie = MockFixtures.movies[0]

        XCTAssertFalse(vm.contains(movieId: movie.id, in: ctx))
        vm.add(movie, modelContext: ctx)
        XCTAssertTrue(vm.contains(movieId: movie.id, in: ctx))
    }

    func testRemoveByItemDeletes() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movie = MockFixtures.movies[0]

        vm.add(movie, modelContext: ctx)
        let row = try XCTUnwrap(try ctx.fetch(FetchDescriptor<WatchlistItem>()).first)

        vm.remove(row, modelContext: ctx)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<WatchlistItem>()).count, 0)
    }

    func testRemoveByMovieIdDeletes() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movie = MockFixtures.movies[0]

        vm.add(movie, modelContext: ctx)
        vm.remove(movieId: movie.id, modelContext: ctx)

        XCTAssertEqual(try ctx.fetch(FetchDescriptor<WatchlistItem>()).count, 0)
    }

    func testRemoveByMovieIdLeavesOtherRowsUntouched() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()

        let target = MockFixtures.movies[0]
        let bystander1 = MockFixtures.movies[1]
        let bystander2 = MockFixtures.movies[2]

        vm.add(target, modelContext: ctx)
        vm.add(bystander1, modelContext: ctx)
        vm.add(bystander2, modelContext: ctx)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<WatchlistItem>()).count, 3)

        vm.remove(movieId: target.id, modelContext: ctx)

        let remaining = try ctx.fetch(FetchDescriptor<WatchlistItem>())
        XCTAssertEqual(remaining.count, 2, "Only the target row should be deleted")
        let remainingIds = Set(remaining.map(\.movieId))
        XCTAssertFalse(remainingIds.contains(target.id),
                       "Target row must be gone")
        XCTAssertTrue(remainingIds.contains(bystander1.id),
                      "Bystander 1 must remain")
        XCTAssertTrue(remainingIds.contains(bystander2.id),
                      "Bystander 2 must remain")
    }

    func testToggleAddsThenRemoves() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movie = MockFixtures.movies[0]

        vm.toggle(movie, modelContext: ctx)
        XCTAssertTrue(vm.contains(movieId: movie.id, in: ctx))

        vm.toggle(movie, modelContext: ctx)
        XCTAssertFalse(vm.contains(movieId: movie.id, in: ctx))
    }

    func testPosterURLRoundTrip() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = WatchlistViewModel()
        let movieWithPoster = MockFixtures.movies.first { $0.posterURL != nil }!
        let movieWithoutPoster = MockFixtures.movies.first { $0.posterURL == nil }!

        vm.add(movieWithPoster, modelContext: ctx)
        vm.add(movieWithoutPoster, modelContext: ctx)

        let rows = try ctx.fetch(FetchDescriptor<WatchlistItem>())
        let withPoster = rows.first { $0.movieId == movieWithPoster.id }!
        let withoutPoster = rows.first { $0.movieId == movieWithoutPoster.id }!

        XCTAssertEqual(withPoster.posterURL, movieWithPoster.posterURL)
        XCTAssertNotNil(withPoster.posterURLString)
        XCTAssertNil(withoutPoster.posterURL)
        XCTAssertNil(withoutPoster.posterURLString)
    }
}
