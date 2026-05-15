import SwiftUI
import YouTubePlayerKit

struct TrailerPlayerView: View {
    let trailer: Trailer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            YouTubePlayerView(YouTubePlayer(source: .video(id: trailer.youtubeKey)))
                .frame(maxWidth: .infinity)
                .aspectRatio(16/9, contentMode: .fit)
                .navigationTitle(trailer.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Zamknij") { dismiss() }
                    }
                }
        }
    }
}
