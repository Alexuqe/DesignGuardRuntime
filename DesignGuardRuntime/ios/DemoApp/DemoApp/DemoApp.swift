import SwiftUI

@main
struct DemoApp: App {
    init() {
        DesignGuardBootstrap.start()
    }

    var body: some Scene {
        WindowGroup {
            SettingsView()
        }
    }
}
