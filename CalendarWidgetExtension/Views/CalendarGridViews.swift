import SwiftUI
import WidgetKit

// MARK: - Widget Background Modifier

/// Cross-version compatible background modifier
struct WidgetBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 14.0, *) {
            content
                .containerBackground(for: .widget) {
                    WidgetBackgroundView()
                }
        } else {
            // macOS 13 fallback: use padding and background
            content
                .padding(8)
                .background(WidgetBackgroundView())
        }
    }
}

extension View {
    func widgetBackground() -> some View {
        modifier(WidgetBackgroundModifier())
    }
}

// MARK: - Widget Entry View

struct CalendarWidgetEntryView: View {
    let entry: CalendarWidgetEntry

    var body: some View {
        ConnectedMonthGridView(
            rows: entry.rows,
            size: entry.size,
            referenceDate: entry.date,
            monthOffset: entry.monthOffset,
            showUSFederalHolidays: entry.showUSFederalHolidays,
            dimWeekends: entry.dimWeekends
        )
        .widgetBackground()
    }
}

private struct ConnectedMonthGridView: View {
    let rows: [[CalendarMonthModel]]
    let size: WidgetSize
    let referenceDate: Date
    let monthOffset: Int
    let showUSFederalHolidays: Bool
    let dimWeekends: Bool

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        ZStack {
            ConnectedMonthGridSurface(cornerRadius: cornerRadius)

            VStack(spacing: 0) {
                GeometryReader { proxy in
                    let cellWidth = proxy.size.width / CGFloat(max(columnCount, 1))
                    let cellHeight = proxy.size.height / CGFloat(max(rowCount, 1))

                    ZStack {
                        VStack(spacing: 0) {
                            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                                HStack(spacing: 0) {
                                    ForEach(row) { month in
                                        MonthView(
                                            model: month,
                                            size: size,
                                            style: .connected,
                                            showUSFederalHolidays: showUSFederalHolidays,
                                            dimWeekends: dimWeekends
                                        )
                                        .frame(width: cellWidth, height: cellHeight)
                                    }
                                }
                            }
                        }

                        ConnectedMonthGridDividers(
                            columns: columnCount,
                            rows: rowCount,
                            separatorColor: separatorColor
                        )
                    }
                }

                if #available(macOS 14.0, *) {
                    WidgetFooterView(
                        size: size,
                        holidays: displayHolidays,
                        monthOffset: monthOffset,
                        showUSFederalHolidays: showUSFederalHolidays,
                        dimWeekends: dimWeekends,
                        separatorColor: separatorColor
                    )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var columnCount: Int {
        rows.map(\.count).max() ?? 1
    }

    private var rowCount: Int {
        rows.count
    }

    private var cornerRadius: CGFloat {
        switch size {
        case .small: return 22
        case .medium: return 24
        case .large: return 24
        case .extraLarge: return 24
        }
    }

    private var separatorColor: Color {
        guard widgetRenderingMode == .fullColor else {
            return Color.primary.opacity(0.18)
        }
        return colorScheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.065)
    }

    /// Holidays to display in the compact footer when holidays are toggled on.
    /// When browsing, start at the first visible holiday, even in a past month.
    private var displayHolidays: [CalendarHoliday] {
        let allHolidays = rows.flatMap { $0 }.flatMap(\.holidays).sorted { $0.date < $1.date }
        if monthOffset != 0 { return Array(allHolidays.prefix(maxFooterHolidays)) }

        let startOfToday = Calendar.current.startOfDay(for: referenceDate)
        let upcoming = allHolidays.filter { $0.date >= startOfToday }
        let selected = upcoming.isEmpty ? Array(allHolidays.suffix(maxFooterHolidays)) : Array(upcoming.prefix(maxFooterHolidays))
        return selected
    }

    private var maxFooterHolidays: Int {
        switch size {
        case .small: return 1
        case .medium: return 1
        case .large: return 3
        case .extraLarge: return 3
        }
    }
}

private struct ConnectedMonthGridSurface: View {
    let cornerRadius: CGFloat

    @Environment(\.colorScheme) var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        if widgetRenderingMode == .fullColor {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
        } else {
            Color.clear
        }
    }

    private var gradientColors: [Color] {
        colorScheme == .dark
            ? [Color.white.opacity(0.05), Color.clear]
            : [Color.white.opacity(0.7), Color.white.opacity(0.3)]
    }

    private var shadowColor: Color {
        colorScheme == .dark ? Color.black.opacity(0.22) : Color.black.opacity(0.055)
    }

    private var shadowRadius: CGFloat {
        colorScheme == .dark ? 3 : 5
    }

    private var shadowY: CGFloat {
        colorScheme == .dark ? 1.5 : 2
    }
}

private struct ConnectedMonthGridDividers: View {
    let columns: Int
    let rows: Int
    let separatorColor: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(1..<columns, id: \.self) { column in
                    Rectangle()
                        .fill(separatorColor)
                        .frame(width: 1)
                        .position(x: proxy.size.width * CGFloat(column) / CGFloat(columns), y: proxy.size.height / 2)
                }

                ForEach(1..<rows, id: \.self) { row in
                    Rectangle()
                        .fill(separatorColor)
                        .frame(height: 1)
                        .position(x: proxy.size.width / 2, y: proxy.size.height * CGFloat(row) / CGFloat(rows))
                }
            }
        }
    }
}

// MARK: - Interactive Footer Bar

@available(macOS 14.0, *)
private struct WidgetFooterView: View {
    let size: WidgetSize
    let holidays: [CalendarHoliday]
    let monthOffset: Int
    let showUSFederalHolidays: Bool
    let dimWeekends: Bool
    let separatorColor: Color

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(separatorColor)
                .frame(height: 1)

            if showStackedHolidayStrip {
                HolidaySummaryStrip(holidays: holidays, size: size)
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, size == .small ? 3 : 4)
                    .padding(.bottom, 1)
            }

            HStack(spacing: chipSpacing) {
                Button(intent: ToggleUSFederalHolidaysIntent()) {
                    WidgetToggleChip(
                        title: size == .medium ? "Holidays" : "US Holidays",
                        systemImage: showUSFederalHolidays ? "flag.fill" : "flag",
                        isOn: showUSFederalHolidays,
                        activeColor: holidayAccentColor,
                        activeBackground: holidayChipBackground,
                        size: size
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Show US federal holidays")
                .accessibilityValue(showUSFederalHolidays ? "On" : "Off")

                Button(intent: ToggleWeekendsIntent()) {
                    WidgetToggleChip(
                        title: "Weekends",
                        systemImage: "circle.lefthalf.filled",
                        isOn: dimWeekends,
                        activeColor: weekendAccentColor,
                        activeBackground: weekendChipBackground,
                        size: size
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dim weekends")
                .accessibilityValue(dimWeekends ? "On" : "Off")

                if size == .medium && showUSFederalHolidays && !holidays.isEmpty {
                    HolidaySummaryStrip(holidays: holidays, size: size)
                        .frame(maxWidth: .infinity)
                } else {
                    Spacer(minLength: 0)
                }

                MonthNavigationView(
                    monthOffset: monthOffset,
                    size: size,
                    separatorColor: separatorColor
                )
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
        }
    }

    private var showStackedHolidayStrip: Bool {
        showUSFederalHolidays && !holidays.isEmpty && size != .medium
    }

    private var horizontalPadding: CGFloat {
        switch size {
        case .small: return 8
        case .medium: return 9
        case .large: return 11
        case .extraLarge: return 10
        }
    }

    private var verticalPadding: CGFloat {
        switch size {
        case .small: return 4
        case .medium: return 5
        case .large: return 6
        case .extraLarge: return 5
        }
    }

    private var chipSpacing: CGFloat {
        size == .small ? 4 : 6
    }

    private var holidayAccentColor: Color {
        colorScheme == .dark
            ? Color(red: 1.0, green: 0.56, blue: 0.52)
            : Color(red: 0.78, green: 0.16, blue: 0.14)
    }

    private var holidayChipBackground: Color {
        colorScheme == .dark
            ? Color(red: 1.0, green: 0.38, blue: 0.34).opacity(0.22)
            : Color(red: 0.90, green: 0.22, blue: 0.20).opacity(0.13)
    }

    private var weekendAccentColor: Color {
        colorScheme == .dark
            ? Color.white
            : Color.accentColor
    }

    private var weekendChipBackground: Color {
        colorScheme == .dark
            ? Color.accentColor.opacity(0.28)
            : Color.accentColor.opacity(0.15)
    }
}

@available(macOS 14.0, *)
private struct MonthNavigationView: View {
    let monthOffset: Int
    let size: WidgetSize
    let separatorColor: Color

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    private var canStepBackward: Bool {
        monthOffset > CalendarWidgetPreferences.monthOffsetBounds.lowerBound
    }

    private var canStepForward: Bool {
        monthOffset < CalendarWidgetPreferences.monthOffsetBounds.upperBound
    }

    var body: some View {
        HStack(spacing: size == .small ? 4 : 6) {
            if monthOffset != 0 {
                Button(intent: ResetMonthIntent()) {
                    Text("Today")
                        .font(.system(size: todayFontSize, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .foregroundStyle(todayForeground)
                        .padding(.horizontal, todayHorizontalPadding)
                        .padding(.vertical, todayVerticalPadding)
                        .background(
                            Capsule(style: .continuous)
                                .fill(todayBackground)
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(todayBorderColor, lineWidth: 0.75)
                        )
                        .widgetAccentable(widgetRenderingMode != .fullColor)
                }
                .accessibilityLabel("Return to current month")
            }

            HStack(spacing: 0) {
                Button(intent: ShiftMonthIntent(by: -1)) {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: arrowIconSize, weight: .semibold))
                        .foregroundStyle(arrowForeground(enabled: canStepBackward))
                        .frame(width: arrowButtonWidth, height: arrowButtonHeight)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Previous month")
                .disabled(!canStepBackward)

                Rectangle()
                    .fill(separatorColor)
                    .frame(width: 1, height: arrowDividerHeight)
                    .accessibilityHidden(true)

                Button(intent: ShiftMonthIntent(by: 1)) {
                    Image(systemName: "chevron.forward")
                        .font(.system(size: arrowIconSize, weight: .semibold))
                        .foregroundStyle(arrowForeground(enabled: canStepForward))
                        .frame(width: arrowButtonWidth, height: arrowButtonHeight)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Next month")
                .disabled(!canStepForward)
            }
            .background(
                Capsule(style: .continuous)
                    .fill(stepperBackground)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(stepperBorderColor, lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
        .fixedSize()
    }

    private var todayFontSize: CGFloat {
        switch size {
        case .small: return 8
        case .medium: return 8.5
        case .large: return 9.5
        case .extraLarge: return 9
        }
    }

    private var todayHorizontalPadding: CGFloat {
        size == .small ? 5.5 : 7
    }

    private var todayVerticalPadding: CGFloat {
        size == .small ? 2.5 : 3
    }

    private var arrowIconSize: CGFloat {
        size == .small ? 8 : 8.5
    }

    private var arrowButtonWidth: CGFloat {
        size == .small ? 18 : 20
    }

    private var arrowButtonHeight: CGFloat {
        size == .small ? 16 : 18
    }

    private var arrowDividerHeight: CGFloat {
        size == .small ? 9 : 10
    }

    private var todayForeground: Color {
        guard widgetRenderingMode == .fullColor else {
            return .primary
        }
        return colorScheme == .dark ? Color.white : Color.accentColor
    }

    private var todayBackground: Color {
        guard widgetRenderingMode == .fullColor else {
            return Color.primary.opacity(0.18)
        }
        return colorScheme == .dark
            ? Color.accentColor.opacity(0.28)
            : Color.accentColor.opacity(0.15)
    }

    private var todayBorderColor: Color {
        guard widgetRenderingMode != .fullColor else {
            return .clear
        }
        return Color.primary.opacity(0.32)
    }

    private var stepperBackground: Color {
        guard widgetRenderingMode == .fullColor else {
            return Color.primary.opacity(0.08)
        }
        return colorScheme == .dark ? Color.white.opacity(0.07) : Color.black.opacity(0.055)
    }

    private var stepperBorderColor: Color {
        guard widgetRenderingMode != .fullColor else {
            return .clear
        }
        return Color.primary.opacity(0.18)
    }

    private func arrowForeground(enabled: Bool) -> Color {
        if widgetRenderingMode != .fullColor {
            return enabled ? .primary : Color.primary.opacity(0.3)
        }
        if colorScheme == .dark {
            return enabled ? Color.white.opacity(0.75) : Color.white.opacity(0.25)
        } else {
            return enabled ? Color.black.opacity(0.65) : Color.black.opacity(0.22)
        }
    }
}

private struct WidgetToggleChip: View {
    let title: String
    let systemImage: String
    let isOn: Bool
    let activeColor: Color
    let activeBackground: Color
    let size: WidgetSize

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        HStack(spacing: size == .small ? 2.5 : 3.5) {
            Image(systemName: systemImage)
                .font(.system(size: iconSize, weight: .semibold))
            if size != .small {
                Text(title)
                    .font(.system(size: fontSize, weight: isOn ? .semibold : .medium))
                    .lineLimit(1)
            }
        }
        .fixedSize()
        .foregroundStyle(chipForeground)
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .background(
            Capsule(style: .continuous)
                .fill(chipBackground)
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(chipBorderColor, lineWidth: 0.75)
        )
        .widgetAccentable(isOn && widgetRenderingMode != .fullColor)
    }

    private var chipForeground: Color {
        if widgetRenderingMode == .fullColor {
            return isOn ? activeColor : inactiveForeground
        }
        return isOn ? .primary : .secondary
    }

    private var chipBackground: Color {
        if widgetRenderingMode == .fullColor {
            return isOn ? activeBackground : inactiveBackground
        }
        return isOn ? Color.primary.opacity(0.18) : Color.primary.opacity(0.08)
    }

    private var chipBorderColor: Color {
        guard widgetRenderingMode != .fullColor, isOn else {
            return .clear
        }
        return Color.primary.opacity(0.32)
    }

    private var fontSize: CGFloat {
        switch size {
        case .small: return 8
        case .medium: return 8.5
        case .large: return 9.5
        case .extraLarge: return 9
        }
    }

    private var iconSize: CGFloat {
        switch size {
        case .small: return 10
        case .medium: return 7.5
        case .large: return 8.5
        case .extraLarge: return 8
        }
    }

    private var horizontalPadding: CGFloat {
        size == .small ? 5.5 : 7
    }

    private var verticalPadding: CGFloat {
        size == .small ? 2.5 : 3
    }

    private var inactiveForeground: Color {
        colorScheme == .dark ? Color.white.opacity(0.55) : Color.black.opacity(0.50)
    }

    private var inactiveBackground: Color {
        colorScheme == .dark ? Color.white.opacity(0.07) : Color.black.opacity(0.055)
    }
}

private struct HolidaySummaryStrip: View {
    let holidays: [CalendarHoliday]
    let size: WidgetSize

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    private static let monthDayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(dotColor)
                .frame(width: 4.5, height: 4.5)
                .widgetAccentable(widgetRenderingMode != .fullColor)

            Text(summaryText)
                .font(.system(size: fontSize, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)

            if size != .medium {
                Spacer(minLength: 0)
            }
        }
    }

    private var summaryText: String {
        holidays.map { holiday in
            let dateLabel = Self.monthDayFormatter.string(from: holiday.date)
            return "\(dateLabel) \(holiday.shortName)"
        }.joined(separator: " · ")
    }

    private var fontSize: CGFloat {
        switch size {
        case .small: return 8
        case .medium: return 8.5
        case .large: return 9
        case .extraLarge: return 9
        }
    }

    private var dotColor: Color {
        guard widgetRenderingMode == .fullColor else {
            return .primary
        }
        return colorScheme == .dark
            ? Color(red: 1.0, green: 0.48, blue: 0.44)
            : Color(red: 0.85, green: 0.20, blue: 0.18)
    }
}

// MARK: - WidgetBackgroundView

/// Consistent background for all widget sizes
struct WidgetBackgroundView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        if widgetRenderingMode != .fullColor {
            Color.clear
        } else if colorScheme == .dark {
            // Dark mode: subtle dark gradient
            LinearGradient(
                colors: [
                    Color(white: 0.15),
                    Color(white: 0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            // Light mode: soft light gradient
            LinearGradient(
                colors: [
                    Color(white: 0.95),
                    Color(white: 0.88)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Preview Provider

#if DEBUG
struct CalendarWidgetPreviews: PreviewProvider {
    static var previews: some View {
        let now = Date()

        Group {
            CalendarWidgetEntryView(entry: CalendarWidgetEntry(date: now, size: .small))
                .previewContext(WidgetPreviewContext(family: .systemSmall))
                .previewDisplayName("1 Month")

            CalendarWidgetEntryView(entry: CalendarWidgetEntry(date: now, size: .medium))
                .previewContext(WidgetPreviewContext(family: .systemMedium))
                .previewDisplayName("2 Months")

            CalendarWidgetEntryView(entry: CalendarWidgetEntry(date: now, size: .large))
                .previewContext(WidgetPreviewContext(family: .systemLarge))
                .previewDisplayName("4 Months")

            if #available(macOS 14.0, *) {
                CalendarWidgetEntryView(entry: CalendarWidgetEntry(date: now, size: .extraLarge))
                    .previewContext(WidgetPreviewContext(family: .systemExtraLarge))
                    .previewDisplayName("6 Months")

                CalendarWidgetEntryView(entry: CalendarWidgetEntry(date: now, size: .extraLarge))
                    .previewContext(WidgetPreviewContext(family: .systemExtraLarge))
                    .previewDisplayName("6 Months Dark")
                    .environment(\.colorScheme, .dark)
            }
        }
    }
}
#endif
