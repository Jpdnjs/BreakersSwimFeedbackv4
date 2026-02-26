import SwiftUI
import SwiftData

@main
struct BreakersSwimFeedbackApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Swimmer.self,
            PracticeFeedbackEntry.self,
            TeamDocument.self
        ])
    }
}
