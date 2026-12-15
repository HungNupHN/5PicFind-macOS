import AppKit
import SwiftUI

@main
struct FivePicFindApp: App {
    @StateObject private var viewModel = MainViewModel()

    init() {
        // Ensure the app activates cleanly when launched from Terminal or .app bundle
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        WindowGroup("5PicFind - Power By ATIN PRODUCTION") {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 1040, minHeight: 700)
                .preferredColorScheme(viewModel.isDarkMode ? .dark : .light)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 1180, height: 760)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
