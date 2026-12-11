
import SwiftUI

@main
struct AEBTDiscordModApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .ignoresSafeArea(.all)
                .preferredColorScheme(.dark)
        }
    }
}
