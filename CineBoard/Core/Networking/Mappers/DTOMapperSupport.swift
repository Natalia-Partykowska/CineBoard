import Foundation

enum DTOMapperSupport {
    static let calendar = Calendar(identifier: .gregorian)

    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static let isoFormatter = ISO8601DateFormatter()

    static func parseDay(_ value: String?) -> Date? {
        guard let normalized = normalizedOptionalString(value) else { return nil }
        return dayFormatter.date(from: normalized)
    }

    static func parseISO8601(_ value: String?) -> Date? {
        guard let normalized = normalizedOptionalString(value) else { return nil }
        return isoFormatter.date(from: normalized)
    }

    static func normalizedOptionalString(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }

    static func year(from date: Date?) -> Int? {
        guard let date else { return nil }
        return calendar.component(.year, from: date)
    }

    static func clampedRating(_ value: Double) -> Double {
        min(max(value, 0), 10)
    }
}
