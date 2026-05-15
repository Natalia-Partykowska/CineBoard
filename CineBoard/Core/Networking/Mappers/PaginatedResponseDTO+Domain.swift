import Foundation

extension PaginatedResponseDTO {
    func toDomain<U>(_ transform: (T) -> U) -> PaginatedPage<U> {
        PaginatedPage(
            page: page,
            totalPages: totalPages,
            totalResults: totalResults,
            items: results.map(transform)
        )
    }
}
