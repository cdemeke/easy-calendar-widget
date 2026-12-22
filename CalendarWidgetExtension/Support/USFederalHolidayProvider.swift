import Foundation

/// A single US federal holiday on a specific calendar date.
struct CalendarHoliday: Identifiable, Hashable {
    let id: String
    let name: String
    let shortName: String
    let month: Int
    let day: Int
    let year: Int
    let date: Date
}

/// Computes the 11 official US federal holidays (5 U.S.C. § 6103) for any year.
struct USFederalHolidayProvider {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    /// Returns all US federal holidays for a given Gregorian year, sorted chronologically.
    func holidays(forYear year: Int) -> [CalendarHoliday] {
        var results: [CalendarHoliday] = []

        // Fixed-date federal holidays
        appendFixed(month: 1, day: 1, year: year, name: "New Year's Day", shortName: "New Year's", to: &results)
        if year >= 2021 {
            appendFixed(month: 6, day: 19, year: year, name: "Juneteenth", shortName: "Juneteenth", to: &results)
        }
        appendFixed(month: 7, day: 4, year: year, name: "Independence Day", shortName: "July 4th", to: &results)
        appendFixed(month: 11, day: 11, year: year, name: "Veterans Day", shortName: "Veterans Day", to: &results)
        appendFixed(month: 12, day: 25, year: year, name: "Christmas Day", shortName: "Christmas", to: &results)

        // Floating federal holidays (nth weekday of month)
        appendNthWeekday(month: 1, weekday: 2, ordinal: 3, year: year, name: "Martin Luther King Jr. Day", shortName: "MLK Day", to: &results)
        appendNthWeekday(month: 2, weekday: 2, ordinal: 3, year: year, name: "Presidents' Day", shortName: "Presidents' Day", to: &results)
        appendLastWeekday(month: 5, weekday: 2, year: year, name: "Memorial Day", shortName: "Memorial Day", to: &results)
        appendNthWeekday(month: 9, weekday: 2, ordinal: 1, year: year, name: "Labor Day", shortName: "Labor Day", to: &results)
        appendNthWeekday(month: 10, weekday: 2, ordinal: 2, year: year, name: "Columbus Day", shortName: "Columbus Day", to: &results)
        appendNthWeekday(month: 11, weekday: 5, ordinal: 4, year: year, name: "Thanksgiving Day", shortName: "Thanksgiving", to: &results)

        return results.sorted { $0.date < $1.date }
    }

    /// Returns a map from day-of-month (1...31) to holiday for a specific year and month.
    func holidaysByDay(year: Int, month: Int) -> [Int: CalendarHoliday] {
        var map: [Int: CalendarHoliday] = [:]
        for holiday in holidays(forYear: year) where holiday.month == month {
            map[holiday.day] = holiday
        }
        return map
    }

    // MARK: - Helpers

    private func appendFixed(
        month: Int,
        day: Int,
        year: Int,
        name: String,
        shortName: String,
        to results: inout [CalendarHoliday]
    ) {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        guard let date = calendar.date(from: components) else { return }

        results.append(CalendarHoliday(
            id: "\(year)-\(month)-\(day)",
            name: name,
            shortName: shortName,
            month: month,
            day: day,
            year: year,
            date: date
        ))
    }

    /// Appends the nth occurrence of a weekday in a month (weekday: 1 = Sunday ... 7 = Saturday).
    private func appendNthWeekday(
        month: Int,
        weekday: Int,
        ordinal: Int,
        year: Int,
        name: String,
        shortName: String,
        to results: inout [CalendarHoliday]
    ) {
        var firstComponents = DateComponents()
        firstComponents.year = year
        firstComponents.month = month
        firstComponents.day = 1
        guard let firstOfMonth = calendar.date(from: firstComponents) else { return }

        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        let offsetToFirst = (weekday - firstWeekday + 7) % 7
        let day = 1 + offsetToFirst + (ordinal - 1) * 7
        appendFixed(month: month, day: day, year: year, name: name, shortName: shortName, to: &results)
    }

    /// Appends the last occurrence of a weekday in a month (weekday: 1 = Sunday ... 7 = Saturday).
    private func appendLastWeekday(
        month: Int,
        weekday: Int,
        year: Int,
        name: String,
        shortName: String,
        to results: inout [CalendarHoliday]
    ) {
        var firstComponents = DateComponents()
        firstComponents.year = year
        firstComponents.month = month
        firstComponents.day = 1
        guard let firstOfMonth = calendar.date(from: firstComponents),
              let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else {
            return
        }

        let lastDay = range.count
        var lastComponents = firstComponents
        lastComponents.day = lastDay
        guard let lastOfMonth = calendar.date(from: lastComponents) else { return }

        let lastWeekday = calendar.component(.weekday, from: lastOfMonth)
        let offsetBack = (lastWeekday - weekday + 7) % 7
        let day = lastDay - offsetBack
        appendFixed(month: month, day: day, year: year, name: name, shortName: shortName, to: &results)
    }
}
