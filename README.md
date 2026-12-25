# Easy Calendar Widget

A clean, minimal macOS widget that keeps one to six months visible right on your desktop or in Notification Center.

**[Download on the Mac App Store](https://apps.apple.com/us/app/easy-calendar-widget/id6757369811?mt=12)** (Free) · **[Direct Download (DMG)](https://github.com/cdemeke/easy-calendar-widget/releases/latest)** · **[Overview Site](https://date.chrisdemeke.com)**

![Easy Calendar Widget in Light Mode and Dark Mode with US Holidays and Weekends toggles](img/widget-overview.png)
*Large 4-month widget on macOS in Light Mode (default) and Dark Mode (with US Holidays and Weekends enabled)*

## Features

- **Connected Multi-Month Panel**: Months share a single glass panel with subtle dividers to maximize readable space.
- **Flexible Sizes**: Display 1, 2, 4, or 6 months across two widgets (`Calendar` and `6-Month Calendar`).
- **Interactive Widget Toggles** *(macOS 14+)*:
  - **US Holidays**: Highlights all 11 US federal holidays directly on the grid and lists upcoming holidays in a compact footer strip.
  - **Weekends**: Subtly dims Saturday and Sunday so weekdays stand out at a glance.
- **Today Highlight & Midnight Refresh**: Clearly marks the current date and updates automatically after local midnight.
- **Light & Dark Mode**: Adapts seamlessly to your macOS appearance.
- **Locale Aware**: Respects your system calendar's first day of the week and localized month/weekday formatting.
- **Private & Lightweight**: Runs with no Dock icon, no external dependencies, no network requests, and no data collection. See [PRIVACY.md](PRIVACY.md).

## Widget Layouts

| Widget | Size | Months Shown | Layout | Minimum macOS |
|---|---|---|---|---|
| **Calendar** | Small | 1 (current) | Single month | macOS 13.0 |
| **Calendar** | Medium | 2 (previous, current) | 2×1 | macOS 13.0 |
| **Calendar** | Large | 4 (previous, current, next 2) | 2×2 | macOS 13.0 |
| **Calendar** | Extra Large | 6 (previous 2, current, next 3) | 3×2 | macOS 14.0 |
| **6-Month Calendar** | Large | 6 (previous 2, current, next 3) | Compact 3×2 | macOS 13.0 |

![Small, Medium, Large 4-Month, and Compact 6-Month widget layouts](img/widget-layouts.png)
*Small (1 month), Medium (2 months), Large Calendar (4 months), and Large 6-Month Calendar (compact 3×2)*

![Extra Large 6-Month Calendar widget in Dark Mode](img/widget-extra-large.png)
*Extra Large 6-month widget in Dark Mode with US Holidays and Weekends enabled (macOS 14+)*

## Requirements

- **macOS 13.0 (Ventura)** or later
- **macOS 14.0 (Sonoma)** or later for interactive widget toggles and the Extra Large widget size

## Installation

### Mac App Store (Recommended)

Install directly from the **[Mac App Store](https://apps.apple.com/us/app/easy-calendar-widget/id6757369811?mt=12)** for automatic updates.

### Direct Download (DMG)

1. Download the latest `EasyCalendarWidget.dmg` from [GitHub Releases](https://github.com/cdemeke/easy-calendar-widget/releases/latest).
2. Open the DMG and drag `EasyCalendarWidget.app` into your `Applications` folder.
3. Launch **Easy Calendar Widget** once to register the widget extension (you can close the setup window afterward).

### Build from Source

Requires **Xcode 15.0+** on macOS 13.0+.

```bash
git clone https://github.com/cdemeke/easy-calendar-widget.git
cd easy-calendar-widget
open EasyCalendarWidget.xcodeproj
```

Press **⌘R** in Xcode to build and run. Debug builds use a separate bundle ID and `Dev -` widget names so they can run side-by-side with the release app.

To run the calendar logic unit tests from the command line:

```bash
swift test
```

## Adding the Widget

1. Right-click your desktop and choose **Edit Widgets…** (or click the date/time in the menu bar to open Notification Center).
2. Search for **Easy Calendar** or **Calendar**.
3. Pick **Calendar** (Small, Medium, Large, or Extra Large) or **6-Month Calendar** (Large).
4. Drag the widget onto your desktop or Notification Center.

On macOS 14+, click **US Holidays** or **Weekends** in the widget footer at any time to toggle holiday highlights and weekend dimming.

## Project Structure

```text
├── EasyCalendarWidget/                       # Host app (registers extension & shows setup guide)
│   ├── EasyCalendarWidgetApp.swift           # App entry point & timeline reload
│   └── ContentView.swift                     # Setup instructions window
│
├── CalendarWidgetExtension/                  # WidgetKit extension
│   ├── CalendarWidgetBundle.swift            # Widget bundle registration
│   ├── CalendarWidget.swift                  # Widget definitions & daily timeline provider
│   ├── Builders/
│   │   └── CalendarMonthBuilder.swift        # Locale-aware month & week grid builder
│   ├── Models/
│   │   ├── CalendarMonthModel.swift          # Day, week, and month models
│   │   └── CalendarWidgetEntry.swift         # Widget timeline entry
│   ├── Support/
│   │   ├── CalendarWidgetIntents.swift       # AppIntents for interactive toggles (macOS 14+)
│   │   ├── CalendarWidgetPreferences.swift   # Persisted toggle preferences
│   │   ├── TimelineRefreshCalculator.swift   # Midnight refresh scheduling
│   │   └── USFederalHolidayProvider.swift    # Statutory US federal holiday calculation
│   └── Views/
│       ├── MonthView.swift                   # Single month grid & day cell styling
│       └── CalendarGridViews.swift           # Connected multi-month layouts & footer bar
│
└── Tests/
    └── CalendarWidgetLogicTests/             # SwiftPM unit tests for date & holiday logic
```

## Tech Stack

- **Swift 5**, **SwiftUI**, **WidgetKit**, and **AppIntents**
- Zero external dependencies

## License

MIT License — see [LICENSE](LICENSE) for details.
