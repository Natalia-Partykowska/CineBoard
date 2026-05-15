import SwiftUI

struct MovieRowItem: View {
    let movie: Movie
    var genres: [Genre] = []

    private var primaryGenre: Genre? {
        guard let firstId = movie.genreIds.first else { return nil }
        return genres.first { $0.id == firstId }
    }

    var body: some View {
        HStack(spacing: 12) {
            RemoteImage(url: movie.posterURL)
                .frame(width: 56, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)

                HStack(spacing: 6) {
                    if let year = movie.releaseYear {
                        Text(String(year))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let primaryGenre {
                        Text("•").font(.caption).foregroundStyle(.secondary)
                        Text(primaryGenre.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                RatingStarsView(value: movie.rating, size: 12)
            }

            Spacer()
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    List {
        MovieRowItem(movie: MockFixtures.movies[0], genres: MockFixtures.genres)
        MovieRowItem(movie: MockFixtures.movies[11], genres: MockFixtures.genres)
    }
}
