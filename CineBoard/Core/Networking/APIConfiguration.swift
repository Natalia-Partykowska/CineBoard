import Foundation

struct APIConfiguration: Equatable {
    let baseURL: URL
    let acceptLanguage: String
    let userAgent: String

    static let local = APIConfiguration(
        baseURL: URL(string: "http://localhost:3000/api/v1")!,
        acceptLanguage: "pl-PL, en-US;q=0.8",
        userAgent: "CineBoard-iOS/1.0 (iOS 17.0)"
    )
}
