import SwiftUI
import SwiftData

struct ReviewView: View {
    @StateObject private var viewModel: ReviewViewModel
    let posterURL: URL?
    @Environment(\.dismiss) private var dismiss

    init(movieId: Int,
         movieTitle: String,
         posterURL: URL?,
         modelContext: ModelContext) {
        _viewModel = StateObject(wrappedValue: ReviewViewModel(
            movieId: movieId,
            movieTitle: movieTitle,
            modelContext: modelContext
        ))
        self.posterURL = posterURL
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        RemoteImage(url: posterURL)
                            .frame(width: 70, height: 105)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        VStack(alignment: .leading) {
                            Text(viewModel.movieTitle)
                                .font(.headline)
                        }
                        Spacer()
                    }
                }

                Section(L.reviewStarsLabel) {
                    RatingStarsView(stars: $viewModel.stars)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                        .accessibilityIdentifier("review.stars")
                }

                Section("Treść") {
                    TextEditor(text: $viewModel.text)
                        .frame(minHeight: 120)
                        .accessibilityIdentifier("review.text")
                        .overlay(alignment: .topLeading) {
                            if viewModel.text.isEmpty {
                                Text(L.reviewPlaceholder)
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 8)
                                    .padding(.leading, 4)
                                    .allowsHitTesting(false)
                            }
                        }
                }
            }
            .navigationTitle(L.reviewTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L.reviewSaveButton) {
                        viewModel.save()
                        dismiss()
                    }
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("review.save")
                }
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: UserReview.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    return ReviewView(
        movieId: 1003,
        movieTitle: "Interstellar",
        posterURL: MockFixtures.movies[2].posterURL,
        modelContext: ModelContext(container)
    )
}
