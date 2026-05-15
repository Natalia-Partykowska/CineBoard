import Foundation

struct WatchProvidersDTO: Decodable {
    let region: String
    let link: URL?
    let flatrate: [WatchProviderDTO]?
    let rent: [WatchProviderDTO]?
    let buy: [WatchProviderDTO]?
}
