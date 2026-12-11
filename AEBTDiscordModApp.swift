import SwiftUI

@main
struct AEBTDiscordModApp: App {
    @StateObject private var settings = AEBTSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .preferredColorScheme(.dark)
        }
    }
}
