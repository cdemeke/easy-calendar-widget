import AppIntents
import WidgetKit

@available(macOS 14.0, *)
struct ToggleUSFederalHolidaysIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle US Federal Holidays"
    static var description = IntentDescription("Shows or hides US federal holiday highlights in Easy Calendar Widget.")

    func perform() async throws -> some IntentResult {
        CalendarWidgetPreferences.shared.toggleUSFederalHolidays()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

@available(macOS 14.0, *)
struct ToggleWeekendsIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle Weekend Dimming"
    static var description = IntentDescription("Dims or restores weekend days in Easy Calendar Widget.")

    func perform() async throws -> some IntentResult {
        CalendarWidgetPreferences.shared.toggleDimWeekends()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
