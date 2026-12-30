import SwiftUI

@main struct LockInApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            TabView {
                TodayView().tabItem { Label("Today", systemImage: "dumbbell") }
                TrendsView().tabItem { Label("Trends", systemImage: "chart.xyaxis.line") }
                FoodView().tabItem { Label("Food", systemImage: "magnifyingglass") }
                SettingsView().tabItem { Label("Settings", systemImage: "slider.horizontal.3") }
            }
            .environmentObject(store)
            .tint(Theme.ivory)
            .preferredColorScheme(.dark)
            .fontDesign(.serif)
        }
    }
}
