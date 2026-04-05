import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var viewModel: CompanionViewModel

    var body: some View {
        Form {
            Section("Relationship") {
                Picker("Tone", selection: $viewModel.toneMode) {
                    ForEach(ToneMode.allCases) { mode in
                        Text(mode.rawValue.capitalized).tag(mode)
                    }
                }

                Picker("Memory mode", selection: $viewModel.memoryMode) {
                    Text("Ask before saving").tag(MemoryMode.askBeforeSaving)
                    Text("Save important moments").tag(MemoryMode.saveImportantMoments)
                    Text("Temporary only").tag(MemoryMode.temporaryOnly)
                }
            }

            Section("Interaction") {
                Toggle("Suggest keep automatically", isOn: $viewModel.autoSuggestKeep)
                Toggle("Show emotion tags", isOn: $viewModel.showEmotionTags)
            }

            Section("Privacy") {
                Button("Delete all memories", role: .destructive) {
                    viewModel.objects.removeAll()
                }
                Button("Export desk") {}
            }
        }
        .navigationTitle("Settings")
    }
}
