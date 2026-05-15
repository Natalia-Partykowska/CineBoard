import Foundation

struct VideoDTO: Decodable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool
    let size: Int?
    let publishedAt: String?
    let thumbnailURL: URL?

    enum CodingKeys: String, CodingKey {
        case id, key, name, site, type, official, size
        case publishedAt = "published_at"
        case thumbnailURL = "thumbnail_url"
    }
}
