import Foundation

enum AppError: Error, Equatable {
    case network(URLError)
    case decoding
    case http(status: Int, code: String, message: String, requestId: String?)
    case rateLimited(retryAfter: TimeInterval?)
    case notFound
    case upstreamUnavailable
    case unknown
}
