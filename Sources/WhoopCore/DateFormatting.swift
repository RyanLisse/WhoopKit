import Foundation

/// Shared date formatting utilities
public enum DateFormatting {
    
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    private static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
    
    /// Parse a date string in YYYY-MM-DD format
    public static func parseDate(_ string: String) -> Date? {
        dateFormatter.date(from: string)
    }
    
    /// Format a date as YYYY-MM-DD
    public static func formatDate(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }
    
    /// Format a date with time (medium date, short time)
    public static func formatDateTime(_ date: Date) -> String {
        dateTimeFormatter.string(from: date)
    }
    
    /// Get start and end of day for a date string
    public static func getDateRange(_ dateString: String?) -> (start: Date?, end: Date?) {
        guard let dateString, let date = parseDate(dateString) else {
            return (nil, nil)
        }
        return dayRange(for: date)
    }

    /// Get start and end of day for a given date
    public static func dayRange(for date: Date) -> (start: Date, end: Date?) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start)
        return (start, end)
    }
}
