import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var viewModel: CompanionViewModel
    @State private var inputText = ""
    @State private var selectedMessage: ChatMessage?

    private let quickChips = [
        "I feel anxious",
        "I need comfort",
        "Just stay with me",
        "I want to reflect"
    ]

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        messageBubble(message)
                            .contextMenu {
                                Button("Keep") { _ = viewModel.keepMessage(message) }
                                Button("Pin to desk") { _ = viewModel.keepMessage(message) }
                                Button("Fold away") {
                                    let objectID = viewModel.keepMessage(message)
                                    viewModel.updateObjectStatus(objectID, status: .folded)
                                }
                                Button("Let go", role: .destructive) {}
                            }
                            .onTapGesture {
                                selectedMessage = message
                            }
                    }
                }
                .padding()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(quickChips, id: \.self) { chip in
                        Button(chip) { inputText = chip }
                            .buttonStyle(.bordered)
                    }
                }
                .padding(.horizontal)
            }

            composer
        }
        .navigationTitle("Companion")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedMessage) { message in
            KeepMenu(message: message)
                .environmentObject(viewModel)
        }
    }

    private var topBar: some View {
        HStack {
            Label("Online", systemImage: "dot.radiowaves.left.and.right")
                .font(.caption)
                .foregroundStyle(.green)

            Spacer()

            NavigationLink("Desk") { DeskView() }
            NavigationLink("Memory") { MemoryView() }
            NavigationLink("Settings") { SettingsView() }
        }
        .padding(.horizontal)
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("Say what's on your mind…", text: $inputText, axis: .vertical)
                .textFieldStyle(.roundedBorder)
            Button {
                viewModel.sendUserMessage(inputText)
                inputText = ""
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
            }
        }
        .padding()
    }

    private func messageBubble(_ message: ChatMessage) -> some View {
        HStack {
            if message.role == .companion { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 6) {
                Text(message.text)
                    .padding(10)
                    .background(message.role == .user ? Color.blue.opacity(0.15) : Color.gray.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                if viewModel.showEmotionTags {
                    Text(message.emotionHint.rawValue.capitalized)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            if message.role == .user { Spacer(minLength: 40) }
        }
    }
}
