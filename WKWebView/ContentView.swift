import SwiftUI

struct ContentView: View {
    @StateObject var settings = SettingsStore.shared
    @StateObject var webViewStore = WebViewStore()
    @State private var progress: Double = 0
    @State private var canGoBack: Bool = false
    @State private var showSettings: Bool = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    // WebView
                    // Removing .edgesIgnoringSafeArea to fix Story clipping under the notch
                    WebViewWrapper(settings: settings, store: webViewStore, progress: $progress, canGoBack: $canGoBack)
                    
                    // Progress Bar
                    if progress < 1.0 {
                        GeometryReader { geometry in
                            Rectangle()
                                .fill(Color.blue)
                                .frame(width: geometry.size.width * CGFloat(progress), height: 2)
                                .animation(.linear, value: progress)
                        }
                        .frame(height: 2)
                    }
                }
                .edgesIgnoringSafeArea(.horizontal) // Still ignore horizontal for full width
                
                // Fixed Bottom Bar
                HStack {
                    Button(action: {
                        webViewStore.loadHome()
                    }) {
                        Image(systemName: "house.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                    }

                    Button(action: {
                        webViewStore.goBack()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(canGoBack ? .primary : .secondary)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(!canGoBack)
                    
                    Button(action: {
                        webViewStore.loadMessages()
                    }) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                    }

                    Button(action: {
                        webViewStore.webView?.reload()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                    }
                    
                    Button(action: {
                        showSettings = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 12)
                .background(Color(.systemBackground))
                .overlay(
                    Divider(), alignment: .top
                )
            }
        }
        // Removed global .edgesIgnoringSafeArea(.top) to protect notch area
        .sheet(isPresented: $showSettings, onDismiss: {
            webViewStore.webView?.reload()
        }) {
            SettingsView()
        }
    }
}

#Preview {
    ContentView()
}
