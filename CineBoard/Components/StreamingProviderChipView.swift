import SwiftUI

struct StreamingProviderChipView: View {
    let provider: WatchProvider

    var body: some View {
        HStack(spacing: 6) {
            RemoteImage(url: provider.logoURL)
                .frame(width: 22, height: 22)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            Text(provider.name)
                .font(.caption.weight(.medium))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.secondary.opacity(0.12), in: Capsule())
    }
}

#Preview {
    HStack {
        StreamingProviderChipView(provider: WatchProvider(id: 8, name: "Netflix",
                                                          logoURL: URL(string: "https://image.tmdb.org/t/p/original/t2yyOv40HZeVlLjYsCsPHnWLk4W.jpg"),
                                                          displayPriority: 1))
        StreamingProviderChipView(provider: WatchProvider(id: 9, name: "Prime", logoURL: nil, displayPriority: 2))
    }
    .padding()
}
