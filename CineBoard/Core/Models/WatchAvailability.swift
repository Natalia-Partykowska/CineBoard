import Foundation

struct WatchAvailability: Hashable {
    let region: String
    let tmdbLink: URL?
    let streaming: [WatchProvider]
    let rent: [WatchProvider]
    let buy: [WatchProvider]

    var hasAny: Bool {
        !streaming.isEmpty || !rent.isEmpty || !buy.isEmpty
    }
}
