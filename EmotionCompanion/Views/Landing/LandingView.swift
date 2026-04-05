import SwiftUI

struct LandingView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Text("Emotional Desk")
                    .font(.largeTitle.bold())
                Text("Not just chats. Keep what matters.")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }

            RoundedRectangle(cornerRadius: 24)
                .fill(.brown.opacity(0.12))
                .overlay(alignment: .topLeading) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("📝 A note you kept")
                        Text("📷 A shared memory")
                        Text("💬 A line that stayed")
                    }
                    .font(.subheadline)
                    .padding()
                }
                .frame(height: 220)

            VStack(spacing: 10) {
                valueRow("Chat with your companion")
                valueRow("Keep meaningful moments")
                valueRow("Organize your emotional space")
            }

            VStack(spacing: 12) {
                NavigationLink("Start chatting") {
                    ChatView()
                }
                .buttonStyle(.borderedProminent)

                NavigationLink("Explore a sample desk") {
                    DeskView()
                }
                .buttonStyle(.bordered)
            }

            Spacer()
        }
        .padding()
    }

    private func valueRow(_ text: String) -> some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text(text)
            Spacer()
        }
        .font(.subheadline)
    }
}
