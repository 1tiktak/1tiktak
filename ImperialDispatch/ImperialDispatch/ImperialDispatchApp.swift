import SwiftUI
import SwiftData

@main
struct ImperialDispatchApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Troop.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier("group.com.imperialdispatch.app")
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .tint(ImperialTheme.crimson)
        }
        .modelContainer(sharedModelContainer)
    }
}
