import SwiftUI
import WebKit

struct WebViewWrapper: UIViewRepresentable {
    @ObservedObject var settings: SettingsStore
    @ObservedObject var store: WebViewStore
    @Binding var progress: Double
    @Binding var canGoBack: Bool
    
    let url = URL(string: "https://www.instagram.com")!
    let userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_4_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.4 Mobile/15E148 Safari/604.1"

    func makeCoordinator() -> WebViewCoordinator {
        WebViewCoordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        // Dynamic Script Injection
        let js = ScriptManager.generateScript(settings: settings)
        let script = WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.addUserScript(script)
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.customUserAgent = userAgent
        webView.allowsBackForwardNavigationGestures = true
        
        // Store the reference
        store.webView = webView
        
        // Progress observation
        context.coordinator.setupProgressObservation(for: webView)
        
        if let url = URL(string: "https://www.instagram.com") {
            let request = URLRequest(url: url)
            webView.load(request)
        }
        
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // If settings change, we could re-inject and reload. 
        // A simple way for MVP is to check if we need a refresh.
        // For now, we'll let the user manually reload or wait for navigation.
        // But let's at least update the user content controller for the NEXT load.
        let js = ScriptManager.generateScript(settings: settings)
        uiView.configuration.userContentController.removeAllUserScripts()
        let script = WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        uiView.configuration.userContentController.addUserScript(script)
    }
}
