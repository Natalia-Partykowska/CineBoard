import Foundation

enum TrailerMapper {
    static func toDomain(_ dto: VideoDTO) -> Trailer? {
        guard dto.site == "YouTube" else { return nil }

        let kind = TrailerKind(rawValue: dto.type) ?? .other
        return Trailer(
            id: dto.id,
            youtubeKey: dto.key,
            title: dto.name,
            kind: kind,
            isOfficial: dto.official,
            publishedAt: DTOMapperSupport.parseISO8601(dto.publishedAt),
            thumbnailURL: dto.thumbnailURL
        )
    }
}
