import Foundation

/// Persists interactive widget display preferences inside the widget extension container.
struct CalendarWidgetPreferences {
    enum Keys {
        static let showUSFederalHolidays = "calendarWidget.showUSFederalHolidays"
        static let dimWeekends = "calendarWidget.dimWeekends"
    }

    static let shared = CalendarWidgetPreferences()

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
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
