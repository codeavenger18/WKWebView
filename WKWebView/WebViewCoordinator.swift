@preconcurrency import WebKit
import SwiftUI

class WebViewCoordinator: NSObject, WKNavigationDelegate {
    var parent: WebViewWrapper
    var observation: NSKeyValueObservation?

    init(_ parent: WebViewWrapper) {
        self.parent = parent
    }

    func setupProgressObservation(for webView: WKWebView) {
        observation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            DispatchQueue.main.async {
                self?.parent.progress = webView.estimatedProgress
                self?.parent.canGoBack = webView.canGoBack
            }
        }
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }

        // Prevent Universal Links from opening the Instagram app
        // We only allow navigation within instagram.com
        if let host = url.host, host.contains("instagram.com") {
            decisionHandler(.allow)
        } else {
            // If it's an external link, we might want to open it in Safari or block it
            // For now, let's allow it but warn that we are focused on Instagram
            // Actually, to prevent app opening, we should check for non-http(s) schemes
            if url.scheme != "http" && url.scheme != "https" {
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        parent.progress = 1.0
        parent.canGoBack = webView.canGoBack
    }
}
