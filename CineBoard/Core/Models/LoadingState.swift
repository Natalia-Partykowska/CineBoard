import Foundation

/// The four states every screen renders against.
enum LoadingState<Value> {
    case idle
    case loading
    case success(Value)
    case failure(AppError)
}

extension LoadingState: Equatable where Value: Equatable {}

extension LoadingState {
    var value: Value? {
        if case .success(let v) = self { return v }
        return nil
    }

    var error: AppError? {
        if case .failure(let e) = self { return e }
        return nil
    }

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}
