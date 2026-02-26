import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().tintColor = UIColor(BreakersTheme.navy)

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor(BreakersTheme.navy)]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(BreakersTheme.navy)]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor(BreakersTheme.cyan)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            PracticeFeedbackView()
                .tabItem { Label("Practice Feedback", systemImage: "figure.pool.swim") }
                .tag(0)

            TeamExpectationsView()
                .tabItem { Label("Team Expectations", systemImage: "checklist") }
                .tag(1)

            TeamInfoView()
                .tabItem { Label("Team Information", systemImage: "info.circle") }
                .tag(2)

            CoachPortalView()
                .tabItem { Label("Coach Portal", systemImage: "lock.shield") }
                .tag(3)
        }
        .tint(BreakersTheme.navy)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Swimmer.self, PracticeFeedbackEntry.self, TeamDocument.self], inMemory: true)
}
