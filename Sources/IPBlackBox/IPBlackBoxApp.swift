import SwiftUI

@main
struct IPBlackBoxApp: App {
    @State private var store = PresetStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 620, height: 420)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
