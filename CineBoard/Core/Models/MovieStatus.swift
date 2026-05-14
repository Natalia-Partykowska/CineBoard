import Foundation

/// Raw values match TMDB `status` strings; anything unrecognised maps to `.unknown`.
enum MovieStatus: String, Codable {
    case released = "Released"
    case postProduction = "Post Production"
    case inProduction = "In Production"
    case planned = "Planned"
    case canceled = "Canceled"
    case rumored = "Rumored"
    case unknown
}
