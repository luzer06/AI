import SwiftUI

struct DeskView: View {
    @EnvironmentObject private var viewModel: CompanionViewModel
    @State private var selectedFilter: ObjectStatus?
    @State private var selectedObject: EmotionalObject?

    var body: some View {
        VStack(spacing: 12) {
            Picker("Desk View", selection: $selectedFilter) {
                Text("All").tag(ObjectStatus?.none)
                Text("Pinned").tag(Optional(ObjectStatus.pinned))
                Text("Recent(Folded)").tag(Optional(ObjectStatus.folded))
                Text("Archived").tag(Optional(ObjectStatus.archived))
            }
            .pickerStyle(.segmented)

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(viewModel.deskObjects(filter: selectedFilter)) { object in
                        ObjectCardView(object: object)
                            .onTapGesture {
                                selectedObject = object
                            }
                    }
                }
                .padding(.vertical, 4)
            }

            if let selected = selectedObject {
                HStack {
                    actionButton("Move") {}
                    actionButton("Fold") { viewModel.updateObjectStatus(selected.id, status: .folded) }
                    actionButton("Archive") { viewModel.updateObjectStatus(selected.id, status: .archived) }
                    actionButton("Release", role: .destructive) { viewModel.updateObjectStatus(selected.id, status: .released) }
                }
            }
        }
        .padding()
        .navigationTitle("Emotional Desk")
        .sheet(item: $selectedObject) { object in
            ObjectDetailDrawer(object: object)
                .environmentObject(viewModel)
        }
    }

    private func actionButton(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(title, role: role, action: action)
            .buttonStyle(.bordered)
    }
}

struct ObjectCardView: View {
    let object: EmotionalObject

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(object.title)
                .font(.headline)
            Text(object.content)
                .font(.subheadline)
                .lineLimit(4)
            HStack {
                Text(object.emotion.rawValue.capitalized)
                Spacer()
                Text(object.status.rawValue.capitalized)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
