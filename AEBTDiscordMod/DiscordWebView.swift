import SwiftUI
import WebKit

struct DiscordWebView: UIViewRepresentable {
    @ObservedObject var settings: AEBTSettings
    var onTripleTap: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true

        // Set the mobile viewport before Discord starts rendering.
        let viewportScript = """
        (() => {
            const setAEBTViewport = () => {
                const root = document.head || document.documentElement;
                if (!root) return;

                let meta = document.querySelector('meta[name="viewport"]');
                if (!meta) {
                    meta = document.createElement('meta');
                    meta.name = 'viewport';
                    root.appendChild(meta);
                }

                const value = 'width=device-width, initial-scale=1.0, viewport-fit=cover';
                if (meta.content !== value) {
                    meta.setAttribute('content', value);
                }
            };

            setAEBTViewport();

            const observer = new MutationObserver(() => setAEBTViewport());
            const startObserver = () => {
                if (document.documentElement) {
                    observer.observe(document.documentElement, {
                        childList: true,
                        subtree: true
                    });
                    setAEBTViewport();
                }
            };

            if (document.documentElement) {
                startObserver();
            } else {
                document.addEventListener('DOMContentLoaded', startObserver, { once: true });
            }
        })();
        """

        let viewportUserScript = WKUserScript(
            source: viewportScript,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: false
        )
        configuration.userContentController.addUserScript(viewportUserScript)

        let webView = WKWebView(frame: .zero, configuration: configuration)

        webView.backgroundColor = .black
        webView.isOpaque = false
        webView.scrollView.backgroundColor = .black

        // Prevent UIKit from adding automatic safe-area insets to the web content.
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.contentInset = .zero
        webView.scrollView.scrollIndicatorInsets = .zero
        webView.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
        webView.insetsLayoutMarginsFromSafeArea = false

        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true

        let tripleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTripleTap)
        )
        tripleTap.numberOfTapsRequired = 3
        tripleTap.cancelsTouchesInView = false
        tripleTap.delegate = context.coordinator
        webView.addGestureRecognizer(tripleTap)

        context.coordinator.onTripleTap = onTripleTap
        context.coordinator.pendingCSS = settings.makeCSS()

        if let url = URL(string: "https://discord.com/app") {
            webView.load(URLRequest(url: url))
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onTripleTap = onTripleTap
        context.coordinator.pendingCSS = settings.makeCSS()

        // Re-apply these in case SwiftUI updates the representable's layout.
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.contentInset = .zero
        webView.scrollView.scrollIndicatorInsets = .zero

        context.coordinator.applyStyle(to: webView)
    }

    final class Coordinator: NSObject,
                             WKNavigationDelegate,
                             WKUIDelegate,
                             UIGestureRecognizerDelegate {
        var onTripleTap: (() -> Void)?
        var pendingCSS = ""

        func applyStyle(to webView: WKWebView) {
            guard !pendingCSS.isEmpty else { return }

            let data = try? JSONSerialization.data(
                withJSONObject: [pendingCSS],
                options: []
            )
            let array = data.flatMap {
                String(data: $0, encoding: .utf8)
            } ?? "[\"\"]"
            let jsValue = String(array.dropFirst().dropLast())

            let script = """
            (() => {
                if (!document.head) return false;

                let style = document.getElementById('aebt-native-style');
                if (!style) {
                    style = document.createElement('style');
                    style.id = 'aebt-native-style';
                    document.head.appendChild(style);
                }

                style.textContent = \(jsValue);
                return true;
            })();
            """

            webView.evaluateJavaScript(script, completionHandler: nil)
        }

        @objc func handleTripleTap() {
            onTripleTap?()
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.scrollView.contentInsetAdjustmentBehavior = .never
            webView.scrollView.contentInset = .zero
            webView.scrollView.scrollIndicatorInsets = .zero
            applyStyle(to: webView)
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil,
               let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }

        @available(iOS 15.0, *)
        func webView(
            _ webView: WKWebView,
            requestMediaCapturePermissionFor origin: WKSecurityOrigin,
            initiatedByFrame frame: WKFrameInfo,
            type: WKMediaCaptureType,
            decisionHandler: @escaping (WKPermissionDecision) -> Void
        ) {
            decisionHandler(.prompt)
        }
    }
}
