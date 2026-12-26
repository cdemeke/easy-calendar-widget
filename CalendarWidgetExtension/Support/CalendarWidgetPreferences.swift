import Foundation

/// Persists interactive widget display preferences inside the widget extension container.
struct CalendarWidgetPreferences {
    enum Keys {
        static let showUSFederalHolidays = "calendarWidget.showUSFederalHolidays"
        static let monthOffset = "calendarWidget.monthOffset"
        static let dimWeekends = "calendarWidget.dimWeekends"
    }

    static let shared = CalendarWidgetPreferences()

    static let monthOffsetBounds = -120...120
    private static let navigationLock = NSLock()

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var monthOffset: Int {
        Self.clampedOffset(defaults.integer(forKey: Keys.monthOffset))
    }

    func shiftMonthOffset(by delta: Int) {
        // Serialize overlapping intents and clamp the step before adding to avoid overflow.
        Self.navigationLock.withLock {
            let current = monthOffset
            let lower = Self.monthOffsetBounds.lowerBound - current
            let upper = Self.monthOffsetBounds.upperBound - current
            let step = min(upper, max(lower, delta))
            defaults.set(current + step, forKey: Keys.monthOffset)
        }
    }

    func resetMonthOffset() {
        Self.navigationLock.withLock {
            defaults.set(0, forKey: Keys.monthOffset)
        }
    }

    private static func clampedOffset(_ offset: Int) -> Int {
        min(monthOffsetBounds.upperBound, max(monthOffsetBounds.lowerBound, offset))
    }

    var showUSFederalHolidays: Bool {
        get { defaults.bool(forKey: Keys.showUSFederalHolidays) }
        nonmutating set { defaults.set(newValue, forKey: Keys.showUSFederalHolidays) }
    }

    var dimWeekends: Bool {
        get { defaults.bool(forKey: Keys.dimWeekends) }
        nonmutating set { defaults.set(newValue, forKey: Keys.dimWeekends) }
    }

    @discardableResult
    func toggleUSFederalHolidays() -> Bool {
        let next = !showUSFederalHolidays
        showUSFederalHolidays = next
        return next
    }

    @discardableResult
    func toggleDimWeekends() -> Bool {
        let next = !dimWeekends
        dimWeekends = next
        return next
    }
}
