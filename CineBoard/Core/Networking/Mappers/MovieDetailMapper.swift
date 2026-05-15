import Foundation

enum MovieDetailMapper {
    static func toDomain(_ dto: MovieDetailDTO) -> MovieDetail {
        let releaseDate = DTOMapperSupport.parseDay(dto.releaseDate)
        let allTrailers = dto.videos.compactMap(TrailerMapper.toDomain)
        let preferredTrailer =
            allTrailers.first(where: { $0.kind == .trailer && $0.isOfficial }) ??
            allTrailers.first(where: { $0.kind == .trailer }) ??
            allTrailers.first

        return MovieDetail(
            id: dto.id,
            title: dto.title,
            originalTitle: DTOMapperSupport.normalizedOptionalString(dto.originalTitle),
            tagline: DTOMapperSupport.normalizedOptionalString(dto.tagline),
            overview: dto.overview,
            status: dto.status.flatMap(MovieStatus.init(rawValue:)) ?? .unknown,
            releaseDate: releaseDate,
            releaseYear: DTOMapperSupport.year(from: releaseDate),
            runtime: dto.runtimeMinutes.map { .seconds(Int64($0 * 60)) },
            runtimeMinutes: dto.runtimeMinutes,
            originalLanguage: DTOMapperSupport.normalizedOptionalString(dto.originalLanguage),
            posterURL: dto.posterURL,
            backdropURL: dto.backdropURL,
            rating: DTOMapperSupport.clampedRating(dto.voteAverage),
            voteCount: dto.voteCount,
            homepage: dto.homepage,
            imdbId: DTOMapperSupport.normalizedOptionalString(dto.imdbId),
            genres: dto.genres.map(GenreMapper.toDomain),
            cast: dto.cast.map {
                CastMember(
                    id: $0.id,
                    name: $0.name,
                    character: $0.character,
                    profileURL: $0.profileURL,
                    order: $0.order
                )
            },
            trailer: preferredTrailer,
            allTrailers: allTrailers,
            watchAvailability: WatchAvailabilityMapper.toDomain(dto.watchProviders)
        )
    }
}
