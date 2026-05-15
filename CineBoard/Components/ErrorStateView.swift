import SwiftUI

struct ErrorStateView: View {
    let message: String
    let retry: (() async -> Void)?

    init(message: String, retry: (() async -> Void)? = nil) {
        self.message = message
        self.retry = retry
    }

    init(error: AppError, retry: (() async -> Void)? = nil) {
        self.message = error.userMessage
        self.retry = retry
    }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundStyle(.orange)
            Text(message)
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            if let retry {
                Button {
                    Task { await retry() }
                } label: {
                    Label(L.stateRetry, systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("retryButton")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

#Preview("Network error") {
    ErrorStateView(error: .network(URLError(.notConnectedToInternet)), retry: { })
}

#Preview("Generic error, no retry") {
    ErrorStateView(error: .unknown)
}
