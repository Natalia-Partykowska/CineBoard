import SwiftUI

struct GenreChipView: View {
    let genre: Genre

    var body: some View {
        Text(genre.name)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.accentColor.opacity(0.18), in: Capsule())
            .foregroundStyle(Color.accentColor)
    }
}

#Preview {
    HStack {
        GenreChipView(genre: Genre(id: 28, name: "Action"))
        GenreChipView(genre: Genre(id: 878, name: "Science Fiction"))
    }
    .padding()
}
