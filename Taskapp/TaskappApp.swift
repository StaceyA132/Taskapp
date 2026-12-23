import SwiftUI

@main
struct TaskappApp: App {
    @State private var store = TaskStore.forLaunch()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Theme.ink)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { store.refreshToday() }
                }
                .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
                    .receive(on: DispatchQueue.main)) { _ in
                    store.refreshToday()
                }
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            TaskListView()
                .tabItem { Label("Tasks", systemImage: "checklist") }
            CalendarScreen()
                .tabItem { Label("Calendar", systemImage: "calendar") }
        }
    }
}
