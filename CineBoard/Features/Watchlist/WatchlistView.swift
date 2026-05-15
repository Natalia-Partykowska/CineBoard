import SwiftUI
import SwiftData

struct WatchlistView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WatchlistItem.addedAt, order: .reverse) private var items: [WatchlistItem]
    @StateObject private var watchlistVM = WatchlistViewModel()

    var body: some View {
        Group {
            if items.isEmpty {
                EmptyStateView(systemImage: "heart", message: L.stateEmptyWatchlist)
            } else {
                List {
                    ForEach(items, id: \.movieId) { item in
                        NavigationLink(value: MovieRoute(id: item.movieId)) {
                            WatchlistRow(item: item)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                watchlistVM.remove(item, modelContext: modelContext)
                            } label: {
                                Label(L.watchlistDelete, systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(L.tabWatchlist)
    }
}

private struct WatchlistRow: View {
    let item: WatchlistItem

    var body: some View {
        HStack(spacing: 12) {
            RemoteImage(url: item.posterURL)
                .frame(width: 56, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                if let year = item.releaseYear {
                    Text(String(year))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                RatingStarsView(value: item.rating, size: 12)
            }
            Spacer()
        }
    }
}

#Preview("empty") {
    NavigationStack {
        WatchlistView()
    }
    .modelContainer(for: [WatchlistItem.self], inMemory: true)
}
