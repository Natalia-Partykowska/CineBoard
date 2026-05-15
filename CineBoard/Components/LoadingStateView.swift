import SwiftUI

struct LoadingStateView: View {
    var message: String = L.stateLoading

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.3)
            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

/// Skeleton placeholder for poster carousels. Animates a shimmer-ish opacity.
struct PosterSkeletonRow: View {
    let count: Int
    @State private var isAnimating = false

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(0..<count, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: 120, height: 180)
                        .opacity(isAnimating ? 0.7 : 1.0)
                }
            }
            .padding(.horizontal)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                isAnimating.toggle()
            }
        }
    }
}

#Preview("Loading") {
    LoadingStateView()
}

#Preview("Poster skeleton") {
    PosterSkeletonRow(count: 6)
}
