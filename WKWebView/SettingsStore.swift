import SwiftUI
import Combine

class SettingsStore: ObservableObject {
    @AppStorage("hideReels") var hideReels: Bool = true
    @AppStorage("hideExplore") var hideExplore: Bool = true
    @AppStorage("hideSuggested") var hideSuggested: Bool = true
    @AppStorage("hideStories") var hideStories: Bool = false
    
    static let shared = SettingsStore()
}
