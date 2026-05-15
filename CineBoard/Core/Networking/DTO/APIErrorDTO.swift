import Foundation

struct APIErrorDTO: Decodable, Error {
    let error: APIErrorBodyDTO
}

struct APIErrorBodyDTO: Decodable {
    let code: String
    let message: String
    let status: Int
    let requestId: String?
    let details: [String: AnyCodable]?

    enum CodingKeys: String, CodingKey {
        case code, message, status, details
        case requestId = "request_id"
    }
}
