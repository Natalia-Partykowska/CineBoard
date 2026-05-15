import Foundation

/// Polish UI copy. Verbatim strings from stage1 §4.3 live here so swapping
/// the language later only touches one file.
enum L {
    // Tabs
    static let tabHome = "Główna"
    static let tabSearch = "Szukaj"
    static let tabGenres = "Gatunki"
    static let tabWatchlist = "Do obejrzenia"

    // Home sections
    static let sectionTrending = "Trendy"
    static let sectionPopular = "Popularne"
    static let sectionUpcoming = "Nadchodzące"
    static let sectionTopRated = "Najwyżej oceniane"

    // States
    static let stateLoading = "Ładowanie…"
    static let stateRetry = "Spróbuj ponownie"
    static let stateEmptySearch = "Wyszukaj swoje ulubione filmy"
    static let stateEmptyWatchlist = "Twoja lista jest pusta"
    static let stateEmptyResults = "Brak wyników"
    static let stateEmptyProviders = "Brak informacji o dostępności"

    // Error messages (stage2 §5.6)
    static let errorNetwork = "Brak połączenia. Spróbuj ponownie."
    static let errorNotFound = "Nie znaleziono filmu."
    static let errorRateLimited = "Za dużo zapytań. Odczekaj chwilę."
    static let errorUpstream = "Usługa chwilowo niedostępna. Spróbuj ponownie."
    static let errorGeneric = "Coś poszło nie tak."

    // Detail
    static let detailWatchTrailer = "Obejrzyj trailer"
    static let detailCast = "Obsada"
    static let detailWhereToWatch = "Gdzie obejrzeć"
    static let detailStreaming = "Streaming"
    static let detailRent = "Wypożyczenie"
    static let detailBuy = "Kup"
    static let detailYourRating = "Twoja ocena"
    static let detailWriteReview = "Napisz recenzję"
    static let detailOverview = "Opis"

    // Review sheet
    static let reviewTitle = "Recenzja"
    static let reviewSaveButton = "Zapisz recenzję"
    static let reviewPlaceholder = "Co myślisz o tym filmie?"
    static let reviewStarsLabel = "Ocena"

    // Watchlist
    static let watchlistDelete = "Usuń"
    static let watchlistAdded = "Dodano do listy"
    static let watchlistRemoved = "Usunięto z listy"

    // Search
    static let searchPlaceholder = "Tytuł filmu"
}

extension AppError {
    /// User-facing message per stage2 §5.6.
    var userMessage: String {
        switch self {
        case .network: return L.errorNetwork
        case .notFound: return L.errorNotFound
        case .rateLimited: return L.errorRateLimited
        case .upstreamUnavailable: return L.errorUpstream
        case .http(_, _, let message, _): return message
        case .decoding, .unknown: return L.errorGeneric
        }
    }
}
