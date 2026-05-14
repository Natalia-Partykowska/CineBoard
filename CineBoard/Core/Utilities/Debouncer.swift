import Foundation

final class Debouncer {
    let interval: TimeInterval
    private var task: Task<Void, Never>?

    init(interval: TimeInterval = 0.3) {
        self.interval = interval
    }

    func call(_ action: @escaping @Sendable () async -> Void) {
        task?.cancel()
        let interval = self.interval
        task = Task {
            try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await action()
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
    }

    deinit {
        task?.cancel()
    }
}
