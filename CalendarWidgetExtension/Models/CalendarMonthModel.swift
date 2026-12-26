import Foundation

/// Month positions relative to the month selected by the navigation controls.
enum MonthRangeMode: String, CaseIterable, Sendable {
    case includePrevious
    case startOnCurrent

    func offsets(for monthCount: Int) -> [Int] {
        guard monthCount > 0 else { return [] }
        let first: Int
        switch (self, monthCount) {
        case (.includePrevious, 2), (.includePrevious, 4): first = -1
        case (.includePrevious, 6): first = -2
        default: first = 0
        }
        return Array(first..<(first + monthCount))
    }
}

// MARK: - CalendarDayModel

/// Represents a single day in the calendar grid
struct CalendarDayModel: Identifiable, Hashable {
    let id: String
    let dayNumber: Int
    let isToday: Bool
    let isPlaceholder: Bool // Empty cell for grid alignment
    let isWeekend: Bool
    let holidayName: String?
    let date: Date?

    var isHoliday: Bool {
        holidayName != nil
    }

    /// Accessibility label for VoiceOver
    var accessibilityLabel: String {
        if isPlaceholder {
            return "Empty"
        }
        guard let date = date else {
            return "Day \(dayNumber)"
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        let formatted = formatter.string(from: date)
        if let holidayName {
            return "\(formatted), \(holidayName)"
        }
        return formatted
    }

    /// Creates an empty placeholder cell
    static func placeholder(id: String) -> CalendarDayModel {
        CalendarDayModel(
            id: id,
            dayNumber: 0,
            isToday: false,
            isPlaceholder: true,
            isWeekend: false,
            holidayName: nil,
            date: nil
        )
    }
}
// MARK: - CalendarWeekModel

/// Represents a single week (row) in the calendar grid
struct CalendarWeekModel: Identifiable, Hashable {
    let id: String
    let days: [CalendarDayModel]
}

// MARK: - CalendarMonthModel

/// Complete model for a single month's calendar display
struct CalendarMonthModel: Identifiable, Hashable {
    let id: String
    let year: Int
    let month: Int
    let title: String
    let weekdaySymbols: [String]
    let weeks: [CalendarWeekModel]
    let containsToday: Bool
    let holidays: [CalendarHoliday]

    /// Accessibility label for the month
    var accessibilityLabel: String {
        "\(title), \(year)"
    }
}
