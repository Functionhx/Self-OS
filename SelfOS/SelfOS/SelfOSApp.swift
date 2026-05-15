import SwiftUI
import SwiftData
import AppKit

@main
struct SelfOSApp: App {
    @State private var environment = AppEnvironment()

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        WindowGroup("Self-OS", id: "main") {
            ContentView()
                .environment(environment)
                .frame(minWidth: 480, idealWidth: 720, maxWidth: 1100,
                       minHeight: 600, idealHeight: 820, maxHeight: 1000)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .modelContainer(environment.modelContainer)

        MenuBarExtra("Self-OS", systemImage: "sparkle") {
            MenuBarContent()
        }
        .menuBarExtraStyle(.menu)
    }
}

private struct MenuBarContent: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("打开 Self-OS") {
            openWindow(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }
        .keyboardShortcut("o", modifiers: [.command, .shift])

        Divider()

        Button("退出 Self-OS") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
