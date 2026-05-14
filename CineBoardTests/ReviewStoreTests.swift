import XCTest
import SwiftData
@testable import CineBoard

@MainActor
final class ReviewStoreTests: XCTestCase {

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: UserReview.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    func testInitialStateForUnreviewedMovie() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)

        let vm = ReviewViewModel(movieId: 1003, movieTitle: "Interstellar", modelContext: ctx)

        XCTAssertEqual(vm.stars, 0)
        XCTAssertEqual(vm.text, "")
        XCTAssertFalse(vm.hasExisting)
        XCTAssertFalse(vm.canSave)
    }

    func testSaveInsertsNewReview() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)

        let vm = ReviewViewModel(movieId: 1003, movieTitle: "Interstellar", modelContext: ctx)
        vm.stars = 5
        vm.text = "Great movie!"
        vm.save()

        let rows = try ctx.fetch(FetchDescriptor<UserReview>())
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows.first?.stars, 5)
        XCTAssertEqual(rows.first?.text, "Great movie!")
        XCTAssertEqual(rows.first?.movieId, 1003)
        XCTAssertEqual(rows.first?.movieTitle, "Interstellar")
    }

    func testSecondSaveUpdatesInPlace() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)

        let vm1 = ReviewViewModel(movieId: 1003, movieTitle: "Interstellar", modelContext: ctx)
        vm1.stars = 3
        vm1.text = "Decent"
        vm1.save()

        let firstRow = try XCTUnwrap(try ctx.fetch(FetchDescriptor<UserReview>()).first)
        let originalCreatedAt = firstRow.createdAt

        Thread.sleep(forTimeInterval: 0.02)

        let vm2 = ReviewViewModel(movieId: 1003, movieTitle: "Interstellar", modelContext: ctx)
        XCTAssertTrue(vm2.hasExisting, "Re-opening should load the existing review")
        XCTAssertEqual(vm2.stars, 3)
        XCTAssertEqual(vm2.text, "Decent")

        vm2.stars = 5
        vm2.text = "Great!"
        vm2.save()

        let rows = try ctx.fetch(FetchDescriptor<UserReview>())
        XCTAssertEqual(rows.count, 1, "Upsert should not create a second row")
        let updated = try XCTUnwrap(rows.first)
        XCTAssertEqual(updated.stars, 5)
        XCTAssertEqual(updated.text, "Great!")
        XCTAssertEqual(updated.createdAt, originalCreatedAt, "createdAt should be preserved")
        XCTAssertGreaterThan(updated.updatedAt, originalCreatedAt,
                             "updatedAt should advance on edit")
    }

    func testCanSaveOnlyWhenStarsSelected() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)
        let vm = ReviewViewModel(movieId: 1003, movieTitle: "Test", modelContext: ctx)

        XCTAssertFalse(vm.canSave)
        vm.stars = 1
        XCTAssertTrue(vm.canSave)
    }

    func testReviewsAreSegregatedByMovieId() throws {
        let container = try makeContainer()
        let ctx = ModelContext(container)

        let vm1 = ReviewViewModel(movieId: 1003, movieTitle: "Interstellar", modelContext: ctx)
        vm1.stars = 4
        vm1.text = "OK"
        vm1.save()

        let vm2 = ReviewViewModel(movieId: 1008, movieTitle: "The Lord of the Rings: The Fellowship of the Ring", modelContext: ctx)
        vm2.stars = 5
        vm2.text = "Excellent"
        vm2.save()

        let rows = try ctx.fetch(FetchDescriptor<UserReview>())
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows.first { $0.movieId == 1003 }?.stars, 4)
        XCTAssertEqual(rows.first { $0.movieId == 1008 }?.stars, 5)
    }
}
