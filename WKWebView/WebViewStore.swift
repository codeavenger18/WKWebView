import WebKit
import SwiftUI

class WebViewStore: ObservableObject {
    var webView: WKWebView?
    
    func goBack() {
        webView?.goBack()
    }
    
    func loadHome() {
        if let url = URL(string: "https://www.instagram.com/") {
            webView?.load(URLRequest(url: url))
        }
    }
    
    func loadMessages() {
        if let url = URL(string: "https://www.instagram.com/direct/inbox/") {
            webView?.load(URLRequest(url: url))
        }
    }
}
