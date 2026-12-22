import SwiftUI
import WidgetKit

/// Main application entry point
/// This app serves as the host for the Calendar Widget extension
@main
struct EasyCalendarWidgetApp: App {
    init() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    WidgetCenter.shared.reloadAllTimelines()
                }
        }
        .windowResizability(.contentSize)
    }
}
