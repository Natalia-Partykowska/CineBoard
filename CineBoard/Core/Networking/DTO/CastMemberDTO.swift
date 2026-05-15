import Foundation

struct CastMemberDTO: Decodable {
    let id: Int
    let name: String
    let character: String
    let profileURL: URL?
    let order: Int

    enum CodingKeys: String, CodingKey {
        case id, name, character, order
        case profileURL = "profile_url"
    }
}
