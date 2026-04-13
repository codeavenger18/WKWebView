import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings = SettingsStore.shared
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Kill Switch")) {
                    Toggle("Hide Reels", isOn: $settings.hideReels)
                    Toggle("Hide Explore/Search", isOn: $settings.hideExplore)
                    Toggle("Hide Suggested Posts", isOn: $settings.hideSuggested)
                    Toggle("Hide Stories", isOn: $settings.hideStories)
                }
                
                Section(header: Text("About")) {
                    Text("FocusBoy Browser v1.0")
                        .foregroundColor(.secondary)
                    Text("Experimental distillation of Instagram.")
                        .font(.caption)
                }
            }
            .navigationTitle("Focus Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
