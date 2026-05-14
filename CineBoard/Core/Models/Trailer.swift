import Foundation

struct Trailer: Identifiable, Hashable {
    let id: String
    let youtubeKey: String
    let title: String
    let kind: TrailerKind
    let isOfficial: Bool
    let publishedAt: Date?
    let thumbnailURL: URL?

    var youtubeURL: URL? {
        URL(string: "https://www.youtube.com/watch?v=\(youtubeKey)")
    }

    var youtubeEmbedURL: URL? {
        URL(string: "https://www.youtube.com/embed/\(youtubeKey)")
    }
}
