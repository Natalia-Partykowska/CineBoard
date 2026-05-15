import SwiftUI

struct EmptyStateView: View {
    let systemImage: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text(message)
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

#Preview("Search empty") {
    EmptyStateView(systemImage: "magnifyingglass", message: L.stateEmptySearch)
}

#Preview("Watchlist empty") {
    EmptyStateView(systemImage: "heart", message: L.stateEmptyWatchlist)
}
