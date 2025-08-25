import SwiftUI

@main
struct CleanSweepApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .preferredColorScheme(appState.colorScheme)
                .frame(minWidth: 600, minHeight: 500)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CleanSweepCommands()
        }
    }
}

struct CleanSweepCommands: Commands {
    var body: some Commands {
        CommandGroup(after: .appInfo) {
            Button("Browse Applications...") {
                // Open file picker
            }
            .keyboardShortcut("o", modifiers: .command)
        }
        
        CommandGroup(after: .windowArrangement) {
            Button("Reset App") {
                // Reset the application state
            }
            .keyboardShortcut("r", modifiers: [.command, .shift])
        }
    }
}
