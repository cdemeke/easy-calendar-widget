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

@available(macOS 14.0, *)
extension MonthRangeMode: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Month Range"
    static var caseDisplayRepresentations: [MonthRangeMode: DisplayRepresentation] = [
        .includePrevious: "Include Previous Months",
        .startOnCurrent: "Start on Current Month"
    ]
}

@available(macOS 14.0, *)
struct CalendarConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Calendar"
    static var description = IntentDescription("Choose where a multi-month calendar starts.")

    @Parameter(title: "Month Range", default: .includePrevious)
    var rangeMode: MonthRangeMode
}

@available(macOS 14.0, *)
struct ShiftMonthIntent: AppIntent {
    static var title: LocalizedStringResource = "Shift Calendar Month"
    static var isDiscoverable = false

    @Parameter(title: "Months", default: 0)
    var delta: Int

    init() {}

    init(by delta: Int) {
        self.delta = delta
    }

    func perform() async throws -> some IntentResult {
        guard delta != 0 else { return .result() }
        CalendarWidgetPreferences.shared.shiftMonthOffset(by: delta)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

@available(macOS 14.0, *)
struct ResetMonthIntent: AppIntent {
    static var title: LocalizedStringResource = "Return to Current Month"
    static var isDiscoverable = false

    func perform() async throws -> some IntentResult {
        CalendarWidgetPreferences.shared.resetMonthOffset()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
