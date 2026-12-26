import WidgetKit
import SwiftUI

// MARK: - CalendarTimelineProvider

/// Both configurations use the same layout and refresh shortly after local midnight.
struct CalendarTimelineProvider: TimelineProvider {
    // The standalone six-month widget uses the 3×2 layout in a large family.
    var fixedSize: WidgetSize? = nil

    func placeholder(in context: TimelineProviderContext) -> CalendarWidgetEntry {
        entry(in: context)
    }

    func getSnapshot(in context: TimelineProviderContext, completion: @escaping (CalendarWidgetEntry) -> Void) {
        completion(entry(in: context))
    }

    func getTimeline(in context: TimelineProviderContext, completion: @escaping (Timeline<CalendarWidgetEntry>) -> Void) {
        completion(timeline(for: entry(in: context)))
    }

    private func entry(
        in context: TimelineProviderContext,
        rangeMode: MonthRangeMode = .includePrevious,
        monthOffset: Int = 0
    ) -> CalendarWidgetEntry {
        let prefs = CalendarWidgetPreferences.shared
        return CalendarWidgetEntry(
            date: Date(),
            size: fixedSize ?? WidgetSize(from: context.family),
            rangeMode: rangeMode,
            monthOffset: monthOffset,
            showUSFederalHolidays: prefs.showUSFederalHolidays,
            dimWeekends: prefs.dimWeekends
        )
    }

    private func timeline(for entry: CalendarWidgetEntry) -> Timeline<CalendarWidgetEntry> {
        let nextUpdate = TimelineRefreshCalculator().nextUpdateDate(from: entry.date)
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }
}

@available(macOS 14.0, *)
extension CalendarTimelineProvider: AppIntentTimelineProvider {
    func snapshot(for configuration: CalendarConfigurationIntent, in context: TimelineProviderContext) async -> CalendarWidgetEntry {
        let offset = context.isPreview ? 0 : CalendarWidgetPreferences.shared.monthOffset
        return entry(in: context, rangeMode: configuration.rangeMode, monthOffset: offset)
    }

    func timeline(for configuration: CalendarConfigurationIntent, in context: TimelineProviderContext) async -> Timeline<CalendarWidgetEntry> {
        let currentEntry = entry(
            in: context,
            rangeMode: configuration.rangeMode,
            monthOffset: CalendarWidgetPreferences.shared.monthOffset
        )
        return timeline(for: currentEntry)
    }
}

// MARK: - CalendarWidget

/// The main multi-size calendar widget.
/// Keeps the original "CalendarWidget" kind so existing widgets upgrade seamlessly.
struct CalendarWidget: Widget {
    let kind: String = "CalendarWidget"

    var body: some WidgetConfiguration {
        makeConfiguration()
    }

    /// Supported widget families for macOS
    private var supportedFamilies: [WidgetFamily] {
        if #available(macOS 14.0, *) {
            return [.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge]
        } else {
            return [.systemSmall, .systemMedium, .systemLarge]
        }
    }

    private var displayName: String {
        #if DEBUG
        "Dev - Calendar"
        #else
        "Calendar"
        #endif
    }

    private var displayDescription: String {
        #if DEBUG
        "DEV BUILD — View 1, 2, 4, or 6 months at a glance."
        #else
        "View 1, 2, 4, or 6 months at a glance."
        #endif
    }

    @available(macOS 14.0, *)
    private func makeConfigurationModern() -> some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: CalendarConfigurationIntent.self,
            provider: CalendarTimelineProvider()
        ) { entry in
            CalendarWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(displayName)
        .description(displayDescription)
        .supportedFamilies(supportedFamilies)
        .contentMarginsDisabled()
    }

    private func makeConfigurationLegacy() -> some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CalendarTimelineProvider()) { entry in
            CalendarWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(displayName)
        .description(displayDescription)
        .supportedFamilies(supportedFamilies)
    }

    private func makeConfiguration() -> some WidgetConfiguration {
        if #available(macOS 14.0, *) {
            return makeConfigurationModern()
        } else {
            return makeConfigurationLegacy()
        }
    }
}

// MARK: - SixMonthCalendarWidget

/// A separate widget that always shows 6 months in a 3x2 grid at the large size.
/// Keeps the original "SixMonthCalendarWidget" kind so existing widgets upgrade seamlessly.
struct SixMonthCalendarWidget: Widget {
    let kind: String = "SixMonthCalendarWidget"

    var body: some WidgetConfiguration {
        makeConfiguration()
    }

    private var displayName: String {
        #if DEBUG
        "Dev - 6-Month Calendar"
        #else
        "6-Month Calendar"
        #endif
    }

    private var displayDescription: String {
        #if DEBUG
        "DEV BUILD — View 6 months at a glance in a 3×2 grid."
        #else
        "View 6 months at a glance in a 3×2 grid."
        #endif
    }

    @available(macOS 14.0, *)
    private func makeConfigurationModern() -> some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: CalendarConfigurationIntent.self,
            provider: CalendarTimelineProvider(fixedSize: .extraLarge)
        ) { entry in
            CalendarWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(displayName)
        .description(displayDescription)
        .supportedFamilies([.systemLarge])
        .contentMarginsDisabled()
    }

    private func makeConfigurationLegacy() -> some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CalendarTimelineProvider(fixedSize: .extraLarge)) { entry in
            CalendarWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(displayName)
        .description(displayDescription)
        .supportedFamilies([.systemLarge])
    }

    private func makeConfiguration() -> some WidgetConfiguration {
        if #available(macOS 14.0, *) {
            return makeConfigurationModern()
        } else {
            return makeConfigurationLegacy()
        }
    }
}
