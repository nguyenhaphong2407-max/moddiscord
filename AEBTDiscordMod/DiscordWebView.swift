import SwiftUI
import WebKit

struct DiscordWebView: UIViewRepresentable {
    @ObservedObject var settings: AEBTSettings
    var onTripleTap: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.backgroundColor = UIColor.black
        webView.isOpaque = false
        webView.scrollView.backgroundColor = UIColor.black
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true

        let tripleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTripleTap))
        tripleTap.numberOfTapsRequired = 3
        tripleTap.cancelsTouchesInView = false
        tripleTap.delegate = context.coordinator
        webView.addGestureRecognizer(tripleTap)
        context.coordinator.onTripleTap = onTripleTap

        webView.load(URLRequest(url: URL(string: "https://discord.com/app")!))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onTripleTap = onTripleTap
        context.coordinator.pendingCSS = settings.makeCSS()
        context.coordinator.applyStyle(to: webView)
    }

    private static func jsString(_ value: String) -> String {
        let data = try! JSONSerialization.data(withJSONObject: [value], options: [])
        let array = String(data: data, encoding: .utf8) ?? "[\"\"]"
        return String(array.dropFirst().dropLast())
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, UIGestureRecognizerDelegate {
        var onTripleTap: (() -> Void)?
        var pendingCSS = ""

        func applyStyle(to webView: WKWebView) {
            guard !pendingCSS.isEmpty else { return }
            let data = try? JSONSerialization.data(withJSONObject: [pendingCSS], options: [])
            let array = data.flatMap { String(data: $0, encoding: .utf8) } ?? "[\"\"]"
            let jsValue = String(array.dropFirst().dropLast())
            let script = """
            (() => {
              if (!document.head) return false;
              let style = document.getElementById('aebt-native-style');
              if (!style) { style = document.createElement('style'); style.id = 'aebt-native-style'; document.head.appendChild(style); }
              style.textContent = \(jsValue);
              return true;
            })();
            """
            webView.evaluateJavaScript(script, completionHandler: nil)
        }

        @objc func handleTripleTap() { onTripleTap?() }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            applyStyle(to: webView)
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }

        @available(iOS 15.0, *)
        func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, decisionHandler: @escaping (WKPermissionDecision) -> Void) {
            decisionHandler(.prompt)
        }
    }
}
