import SwiftUI

struct MovieCard: View {
    let movie: Movie
    var width: CGFloat = 130

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RemoteImage(url: movie.posterURL)
                .frame(width: width, height: width * 1.5)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                )

            Text(movie.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .frame(width: width, alignment: .leading)

            if let year = movie.releaseYear {
                Text(String(year))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview("With poster") {
    MovieCard(movie: MockFixtures.movies[0])
        .padding()
}

#Preview("Without poster") {
    MovieCard(movie: MockFixtures.movies[11])
        .padding()
}
