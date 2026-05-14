import Foundation

struct WatchProvider: Identifiable, Hashable {
    let id: Int
    let name: String
    let logoURL: URL?
    let displayPriority: Int
}
