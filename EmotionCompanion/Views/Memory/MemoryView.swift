import SwiftUI

struct MemoryView: View {
    @EnvironmentObject private var viewModel: CompanionViewModel
    @State private var selectedTab: ObjectStatus = .pinned
    @State private var selectedEmotion: EmotionTag?

    var filteredObjects: [EmotionalObject] {
        viewModel.objects.filter {
            $0.status == selectedTab && (selectedEmotion == nil || $0.emotion == selectedEmotion)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Picker("Memory Tabs", selection: $selectedTab) {
                Text("Saved").tag(ObjectStatus.pinned)
                Text("Folded").tag(ObjectStatus.folded)
                Text("Archived").tag(ObjectStatus.archived)
                Text("Released").tag(ObjectStatus.released)
            }
            .pickerStyle(.segmented)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    Button("All") { selectedEmotion = nil }
                        .buttonStyle(.bordered)
                    ForEach(EmotionTag.allCases) { tag in
                        Button(tag.rawValue.capitalized) { selectedEmotion = tag }
                            .buttonStyle(.bordered)
                    }
                }
            }

            List(filteredObjects) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title).font(.headline)
                    Text(item.content).lineLimit(2)
                    Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .swipeActions {
                    Button("To Desk") { viewModel.updateObjectStatus(item.id, status: .pinned) }
                    Button("Delete", role: .destructive) { viewModel.updateObjectStatus(item.id, status: .released) }
                }
            }
            .listStyle(.plain)
        }
        .padding()
        .navigationTitle("Memory / Archive")
    }
}
