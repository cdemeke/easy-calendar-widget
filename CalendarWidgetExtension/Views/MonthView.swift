import SwiftUI
import WidgetKit

// MARK: - MonthView

/// Displays a single month calendar with neumorphism-inspired styling
struct MonthView: View {
    let model: CalendarMonthModel
    let size: WidgetSize
    var style: MonthViewStyle = .card
    var showUSFederalHolidays: Bool = false
    var dimWeekends: Bool = false

    @Environment(\.colorScheme) var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        VStack(alignment: .leading, spacing: spacing.vertical) {
            // Month title
            Text(model.title)
                .font(titleFont)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .accessibilityLabel(model.accessibilityLabel)

            // Weekday header row
            WeekdayHeaderView(symbols: model.weekdaySymbols, size: size)

            // Day grid
            VStack(spacing: spacing.dayRow) {
                ForEach(model.weeks) { week in
                    WeekRowView(
                        week: week,
                        size: size,
                        showUSFederalHolidays: showUSFederalHolidays,
                        dimWeekends: dimWeekends
                    )
                }
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .modifier(
            MonthViewSurfaceModifier(
                style: style,
                isFullColor: widgetRenderingMode == .fullColor,
                background: cardBackground,
                cornerRadius: cornerRadius,
                shadowColor: shadowColor,
                shadowRadius: shadowRadius,
                shadowY: shadowY
            )
        )
    }

    // MARK: - Sizing Properties

    private var titleFont: Font {
        switch size {
        case .small:
            return .system(size: 10.5, weight: .semibold)
        case .medium:
            return .system(size: 11.5, weight: .semibold)
        case .large:
            return .system(size: 12.5, weight: .semibold)
        case .extraLarge:
            return .system(size: 11.5, weight: .semibold)
        }
    }

    private var spacing: (vertical: CGFloat, dayRow: CGFloat) {
        switch size {
        case .small:
            return (2.5, 1.5)
        case .medium:
            return (3, 1.5)
        case .large:
            return (3.5, 2)
        case .extraLarge:
            return (3, 1.5)
        }
    }

    private var horizontalPadding: CGFloat {
        switch size {
        case .small: return 8
        case .medium: return 9
        case .large: return 11
        case .extraLarge: return 7
        }
    }

    private var verticalPadding: CGFloat {
        switch size {
        case .small: return 5
        case .medium: return 6
        case .large: return 7
        case .extraLarge: return 6
        }
    }

    private var cornerRadius: CGFloat {
        switch size {
        case .small: return 12
        case .medium: return 14
        case .large: return 16
        case .extraLarge: return 14
        }
    }

    private var shadowRadius: CGFloat {
        colorScheme == .dark ? 3 : 5
    }

    private var shadowY: CGFloat {
        colorScheme == .dark ? 1.5 : 2
    }

    private var shadowColor: Color {
        colorScheme == .dark
            ? Color.black.opacity(0.22)
            : Color.black.opacity(0.055)
    }

    @ViewBuilder
    private var cardBackground: some View {
        if widgetRenderingMode != .fullColor {
            Color.clear
        } else if colorScheme == .dark {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.05),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
        } else {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.7),
                                    Color.white.opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
        }
    }
}

// MARK: - WeekdayHeaderView

/// Displays the weekday symbols row
struct WeekdayHeaderView: View {
    let symbols: [String]
    let size: WidgetSize

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(font)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var font: Font {
        switch size {
        case .small: return .system(size: 8)
        case .medium: return .system(size: 9)
        case .large: return .system(size: 10)
        case .extraLarge: return .system(size: 9)
        }
    }
}

// MARK: - WeekRowView

/// Displays a single week row of days
struct WeekRowView: View {
    let week: CalendarWeekModel
    let size: WidgetSize
    var showUSFederalHolidays: Bool = false
    var dimWeekends: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            ForEach(week.days) { day in
                DayView(
                    day: day,
                    size: size,
                    showUSFederalHolidays: showUSFederalHolidays,
                    dimWeekends: dimWeekends
                )
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - DayView

/// Displays a single day cell with optional "today", US holiday, and weekend styling
struct DayView: View {
    let day: CalendarDayModel
    let size: WidgetSize
    var showUSFederalHolidays: Bool = false
    var dimWeekends: Bool = false

    @Environment(\.colorScheme) var colorScheme
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    private var isHighlightedHoliday: Bool {
        showUSFederalHolidays && day.isHoliday && !day.isPlaceholder
    }

    var body: some View {
        ZStack {
            if day.isToday {
                Circle()
                    .fill(todayBackgroundColor)
                    .frame(width: badgeCircleSize, height: badgeCircleSize)
                    .widgetAccentable(widgetRenderingMode != .fullColor)

                if isHighlightedHoliday {
                    Circle()
                        .strokeBorder(todayHolidayRingColor, lineWidth: 1.25)
                        .frame(width: badgeCircleSize, height: badgeCircleSize)
                }
            } else if isHighlightedHoliday {
                if widgetRenderingMode == .fullColor {
                    Circle()
                        .fill(holidayBackgroundColor)
                        .frame(width: badgeCircleSize, height: badgeCircleSize)
                } else {
                    Circle()
                        .fill(Color.primary.opacity(0.08))
                        .overlay(
                            Circle()
                                .strokeBorder(Color.primary.opacity(0.5), lineWidth: 0.75)
                        )
                        .frame(width: badgeCircleSize, height: badgeCircleSize)
                }
            }

            if !day.isPlaceholder {
                Text("\(day.dayNumber)")
                    .font(font)
                    .fontWeight(dayFontWeight)
                    .foregroundStyle(dayTextColor)
                    .widgetAccentable(day.isToday && widgetRenderingMode != .fullColor)
            }
        }
        .frame(height: rowHeight)
        .accessibilityLabel(day.accessibilityLabel)
        .accessibilityHidden(day.isPlaceholder)
    }

    // MARK: - Sizing & Colors

    private var font: Font {
        switch size {
        case .small: return .system(size: 8.5)
        case .medium: return .system(size: 9.5)
        case .large: return .system(size: 10.5)
        case .extraLarge: return .system(size: 9.5)
        }
    }

    private var rowHeight: CGFloat {
        switch size {
        case .small: return 11
        case .medium: return 12
        case .large: return 14
        case .extraLarge: return 12.5
        }
    }

    private var badgeCircleSize: CGFloat {
        switch size {
        case .small: return 12.5
        case .medium: return 13.5
        case .large: return 16
        case .extraLarge: return 14
        }
    }

    private var dayFontWeight: Font.Weight {
        if day.isToday {
            return .bold
        }
        if isHighlightedHoliday {
            return .semibold
        }
        return .regular
    }

    private var dayTextColor: Color {
        if day.isToday {
            return todayTextColor
        }
        if isHighlightedHoliday {
            return widgetRenderingMode == .fullColor ? holidayAccentColor : .primary
        }
        if dimWeekends && day.isWeekend {
            guard widgetRenderingMode == .fullColor else {
                return Color.primary.opacity(0.45)
            }
            return colorScheme == .dark
                ? Color.white.opacity(0.36)
                : Color.black.opacity(0.34)
        }
        return .primary
    }

    private var todayBackgroundColor: Color {
        guard widgetRenderingMode == .fullColor else {
            return Color.primary.opacity(0.24)
        }
        return colorScheme == .dark
            ? Color.accentColor.opacity(0.32)
            : Color.accentColor.opacity(0.16)
    }

    private var todayTextColor: Color {
        guard widgetRenderingMode == .fullColor else {
            return .primary
        }
        return colorScheme == .dark
            ? Color.white
            : Color.accentColor
    }

    private var todayHolidayRingColor: Color {
        guard widgetRenderingMode == .fullColor else {
            return Color.primary.opacity(0.85)
        }
        return holidayAccentColor
    }

    private var holidayBackgroundColor: Color {
        colorScheme == .dark
            ? Color(red: 1.0, green: 0.38, blue: 0.34).opacity(0.24)
            : Color(red: 0.90, green: 0.22, blue: 0.20).opacity(0.14)
    }

    private var holidayAccentColor: Color {
        colorScheme == .dark
            ? Color(red: 1.0, green: 0.56, blue: 0.52)
            : Color(red: 0.78, green: 0.16, blue: 0.14)
    }
}

// MARK: - WidgetSize

/// Represents the widget size for layout calculations
enum WidgetSize {
    case small
    case medium
    case large
    case extraLarge

    init(from family: WidgetFamily) {
        switch family {
        case .systemSmall:
            self = .small
        case .systemMedium:
            self = .medium
        case .systemLarge:
            self = .large
        case .systemExtraLarge:
            self = .extraLarge
        @unknown default:
            self = .medium
        }
    }
}

enum MonthViewStyle {
    case card
    case connected
}

private struct MonthViewSurfaceModifier<Background: View>: ViewModifier {
    let style: MonthViewStyle
    let isFullColor: Bool
    let background: Background
    let cornerRadius: CGFloat
    let shadowColor: Color
    let shadowRadius: CGFloat
    let shadowY: CGFloat

    func body(content: Content) -> some View {
        switch style {
        case .card where isFullColor:
            content
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
        case .card, .connected:
            content
        }
    }
}
