import Foundation

extension APIErrorDTO {
    func toAppError(httpStatus: Int) -> AppError {
        switch (httpStatus, error.code) {
        case (401, _):
            return .http(status: httpStatus,
                         code: error.code,
                         message: error.message,
                         requestId: error.requestId)
        case (404, "MOVIE_NOT_FOUND"), (404, "GENRE_NOT_FOUND"):
            return .notFound
        case (429, "RATE_LIMITED"):
            return .rateLimited(retryAfter: nil)
        case (502, "UPSTREAM_ERROR"), (504, "UPSTREAM_TIMEOUT"):
            return .upstreamUnavailable
        default:
            return .http(status: httpStatus,
                         code: error.code,
                         message: error.message,
                         requestId: error.requestId)
        }
    }
}
