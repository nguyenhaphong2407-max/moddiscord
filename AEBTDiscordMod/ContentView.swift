
import SwiftUI

struct ContentView: View {
    @StateObject private var settings = AEBTSettings()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                    .ignoresSafeArea()

                DiscordWebView(
                    settings: settings,
                    onTripleTap: {
                        // Triple tap callback
                    }
                )
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .background(Color.black)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .ignoresSafeArea(.all)
        }
        .ignoresSafeArea(.all)
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
}
