import Foundation
import WidgetKit

/// The timeline entry containing only the months visible in this widget.
struct CalendarWidgetEntry: TimelineEntry {
    let date: Date
    let size: WidgetSize
    let rows: [[CalendarMonthModel]]
    let monthOffset: Int
    let showUSFederalHolidays: Bool
    let dimWeekends: Bool

    init(
        date: Date,
        size: WidgetSize,
        rangeMode: MonthRangeMode = .includePrevious,
        monthOffset: Int = 0,
        showUSFederalHolidays: Bool = false,
        dimWeekends: Bool = false
    ) {
        self.date = date
        self.size = size
        self.monthOffset = monthOffset
        self.showUSFederalHolidays = showUSFederalHolidays
        self.dimWeekends = dimWeekends

        let (columns, rowCount) = size.gridDimensions
        let months = CalendarMonthBuilder(referenceDate: date).buildMonthModels(
            count: columns * rowCount,
            rangeMode: rangeMode,
            monthOffset: monthOffset
        )
        self.rows = (0..<rowCount).map { row in
            Array(months.dropFirst(row * columns).prefix(columns))
        }
    }
}

private extension WidgetSize {
    var gridDimensions: (columns: Int, rows: Int) {
        switch self {
        case .small: return (1, 1)
        case .medium: return (2, 1)
        case .large: return (2, 2)
        case .extraLarge: return (3, 2)
        }
    }
}
