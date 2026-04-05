import SwiftUI

struct KeepMenu: View {
    @EnvironmentObject private var viewModel: CompanionViewModel
    @Environment(\.dismiss) private var dismiss
    let message: ChatMessage

    var body: some View {
        NavigationStack {
            List {
                Button("Keep") {
                    _ = viewModel.keepMessage(message)
                    dismiss()
                }
                Button("Pin to desk") {
                    _ = viewModel.keepMessage(message)
                    dismiss()
                }
                Button("Fold away") {
                    let id = viewModel.keepMessage(message)
                    viewModel.updateObjectStatus(id, status: .folded)
                    dismiss()
                }
                Button("Let go", role: .destructive) {
                    dismiss()
                }
            }
            .navigationTitle("Message Actions")
        }
    }
}
