import SwiftUI

struct ObjectDetailDrawer: View {
    @EnvironmentObject private var viewModel: CompanionViewModel
    @Environment(\.dismiss) private var dismiss

    let object: EmotionalObject

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(object.title)
                    .font(.title3.bold())
                Text(object.content)
                Text("Emotion: \(object.emotion.rawValue.capitalized)")
                    .foregroundStyle(.secondary)
                Text("Created: \(object.createdAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    Button("Pin to desk") {
                        viewModel.updateObjectStatus(object.id, status: .pinned)
                        dismiss()
                    }
                    Button("Move to archive") {
                        viewModel.updateObjectStatus(object.id, status: .archived)
                        dismiss()
                    }
                    Button("Release", role: .destructive) {
                        viewModel.updateObjectStatus(object.id, status: .released)
                        dismiss()
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Object Detail")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
