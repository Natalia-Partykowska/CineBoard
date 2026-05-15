import Foundation

enum WatchAvailabilityMapper {
    static func toDomain(_ dto: WatchProvidersDTO?) -> WatchAvailability? {
        guard let dto else { return nil }

        return WatchAvailability(
            region: dto.region,
            tmdbLink: dto.link,
            streaming: (dto.flatrate ?? []).map(toDomain),
            rent: (dto.rent ?? []).map(toDomain),
            buy: (dto.buy ?? []).map(toDomain)
        )
    }

    static func toDomain(_ dto: WatchProviderDTO) -> WatchProvider {
        WatchProvider(
            id: dto.id,
            name: dto.name,
            logoURL: dto.logoURL,
            displayPriority: dto.displayPriority
        )
    }
}
