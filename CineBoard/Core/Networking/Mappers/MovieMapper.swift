import Foundation

enum MovieMapper {
    static func toDomain(_ dto: MovieSummaryDTO) -> Movie {
        let releaseDate = DTOMapperSupport.parseDay(dto.releaseDate)

        return Movie(
            id: dto.id,
            title: dto.title,
            originalTitle: DTOMapperSupport.normalizedOptionalString(dto.originalTitle),
            overview: dto.overview,
            posterURL: dto.posterURL,
            backdropURL: dto.backdropURL,
            releaseDate: releaseDate,
            releaseYear: DTOMapperSupport.year(from: releaseDate),
            rating: DTOMapperSupport.clampedRating(dto.voteAverage),
            voteCount: dto.voteCount,
            genreIds: dto.genreIds,
            originalLanguage: DTOMapperSupport.normalizedOptionalString(dto.originalLanguage)
        )
    }
}
