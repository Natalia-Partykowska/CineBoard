import Foundation

final class APIClient: MoviesAPI {
    private let session: URLSession
    private let configuration: APIConfiguration
    private let decoder: JSONDecoder

    init(
        session: URLSession = .shared,
        configuration: APIConfiguration = .local,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.session = session
        self.configuration = configuration
        self.decoder = decoder
    }

    func fetchTrending(window: TimeWindow, page: Int) async throws -> PaginatedPage<Movie> {
        let dto: PaginatedResponseDTO<MovieSummaryDTO> = try await get(
            path: "/movies/trending",
            queryItems: [
                URLQueryItem(name: "time_window", value: window.rawValue),
                URLQueryItem(name: "page", value: String(page))
            ]
        )
        return dto.toDomain(MovieMapper.toDomain)
    }

    func fetchPopular(page: Int) async throws -> PaginatedPage<Movie> {
        let dto: PaginatedResponseDTO<MovieSummaryDTO> = try await get(
            path: "/movies/popular",
            queryItems: [URLQueryItem(name: "page", value: String(page))]
        )
        return dto.toDomain(MovieMapper.toDomain)
    }

    func fetchUpcoming(page: Int) async throws -> PaginatedPage<Movie> {
        let dto: PaginatedResponseDTO<MovieSummaryDTO> = try await get(
            path: "/movies/upcoming",
            queryItems: [URLQueryItem(name: "page", value: String(page))]
        )
        return dto.toDomain(MovieMapper.toDomain)
    }

    func fetchTopRated(page: Int) async throws -> PaginatedPage<Movie> {
        let dto: PaginatedResponseDTO<MovieSummaryDTO> = try await get(
            path: "/movies/top-rated",
            queryItems: [URLQueryItem(name: "page", value: String(page))]
        )
        return dto.toDomain(MovieMapper.toDomain)
    }

    func search(query: String, page: Int) async throws -> PaginatedPage<Movie> {
        let dto: PaginatedResponseDTO<MovieSummaryDTO> = try await get(
            path: "/movies/search",
            queryItems: [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: String(page))
            ]
        )
        return dto.toDomain(MovieMapper.toDomain)
    }

    func fetchMovie(id: Int) async throws -> MovieDetail {
        let dto: MovieDetailDTO = try await get(path: "/movies/\(id)")
        return MovieDetailMapper.toDomain(dto)
    }

    func fetchGenres() async throws -> [Genre] {
        let dto: GenresListDTO = try await get(path: "/genres")
        return dto.genres.map(GenreMapper.toDomain)
    }

    func fetchMovies(genreId: Int, sortBy: GenreSort, page: Int) async throws -> PaginatedPage<Movie> {
        let dto: PaginatedResponseDTO<MovieSummaryDTO> = try await get(
            path: "/genres/\(genreId)/movies",
            queryItems: [
                URLQueryItem(name: "sort_by", value: sortBy.rawValue),
                URLQueryItem(name: "page", value: String(page))
            ]
        )
        return dto.toDomain(MovieMapper.toDomain)
    }

    private func get<Response: Decodable>(
        path: String,
        queryItems: [URLQueryItem] = []
    ) async throws -> Response {
        let request = try makeRequest(path: path, queryItems: queryItems)

        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AppError.unknown
            }

            guard 200..<300 ~= httpResponse.statusCode else {
                throw try mapHTTPError(data: data, response: httpResponse)
            }

            do {
                return try decoder.decode(Response.self, from: data)
            } catch {
                throw AppError.decoding
            }
        } catch let error as AppError {
            throw error
        } catch let error as URLError {
            throw AppError.network(error)
        } catch {
            throw AppError.unknown
        }
    }

    private func makeRequest(
        path: String,
        queryItems: [URLQueryItem]
    ) throws -> URLRequest {
        guard var components = URLComponents(
            url: configuration.baseURL.appendingPathComponent(trimmedPath(path)),
            resolvingAgainstBaseURL: false
        ) else {
            throw AppError.unknown
        }

        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            throw AppError.unknown
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(configuration.acceptLanguage, forHTTPHeaderField: "Accept-Language")
        request.setValue(configuration.userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue(UUID().uuidString, forHTTPHeaderField: "X-Request-ID")
        return request
    }

    private func mapHTTPError(data: Data, response: HTTPURLResponse) throws -> AppError {
        if let apiError = try? decoder.decode(APIErrorDTO.self, from: data) {
            return apiError.toAppError(httpStatus: response.statusCode)
        }

        return .http(
            status: response.statusCode,
            code: "HTTP_\(response.statusCode)",
            message: HTTPURLResponse.localizedString(forStatusCode: response.statusCode),
            requestId: response.value(forHTTPHeaderField: "X-Request-ID")
        )
    }

    private func trimmedPath(_ path: String) -> String {
        path.hasPrefix("/") ? String(path.dropFirst()) : path
    }
}
