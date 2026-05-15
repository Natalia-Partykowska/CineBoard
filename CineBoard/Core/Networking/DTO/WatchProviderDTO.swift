import Foundation

struct WatchProviderDTO: Decodable {
    let id: Int
    let name: String
    let logoURL: URL?
    let displayPriority: Int

    enum CodingKeys: String, CodingKey {
        case id, name
        case logoURL = "logo_url"
        case displayPriority = "display_priority"
    }
}
