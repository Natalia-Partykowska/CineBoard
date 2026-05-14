import Foundation

struct PaginatedPage<Item> {
    let page: Int
    let totalPages: Int
    let totalResults: Int
    let items: [Item]

    var hasMorePages: Bool { page < totalPages }
    var nextPage: Int? { hasMorePages ? page + 1 : nil }
}

extension PaginatedPage: Equatable where Item: Equatable {}
extension PaginatedPage: Hashable where Item: Hashable {}
