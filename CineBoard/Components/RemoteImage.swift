import SwiftUI
import Kingfisher

/// Kingfisher-backed remote image with a neutral placeholder on nil/failure.
struct RemoteImage: View {
    let url: URL?
    var contentMode: SwiftUI.ContentMode = .fill

    var body: some View {
        if let url {
            KFImage(url)
                .resizable()
                .placeholder { placeholder }
                .fade(duration: 0.2)
                .cancelOnDisappear(true)
                .aspectRatio(contentMode: contentMode)
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.gray.opacity(0.2)
            Image(systemName: "film")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("RemoteImage with URL") {
    RemoteImage(url: URL(string: "https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg"))
        .frame(width: 200, height: 300)
}

#Preview("RemoteImage nil") {
    RemoteImage(url: nil)
        .frame(width: 200, height: 300)
}
