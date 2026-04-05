import SwiftUI

@MainActor
final class CompanionViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = [
        ChatMessage(role: .companion, text: "I am here with you. What felt heavy today?", emotionHint: .comfort)
    ]
    @Published var objects: [EmotionalObject] = []

    @Published var toneMode: ToneMode = .gentle
    @Published var memoryMode: MemoryMode = .askBeforeSaving
    @Published var autoSuggestKeep: Bool = true
    @Published var showEmotionTags: Bool = true

    func sendUserMessage(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }

        messages.append(ChatMessage(role: .user, text: clean, emotionHint: inferEmotion(from: clean)))
        let reply = companionReply(for: clean)
        messages.append(ChatMessage(role: .companion, text: reply.text, emotionHint: reply.emotion))
    }

    @discardableResult
    func keepMessage(_ message: ChatMessage) -> UUID {
        let object = EmotionalObject(
            title: message.role == .user ? "My thought" : "Companion moment",
            content: message.text,
            emotion: message.emotionHint,
            status: .pinned,
            sourceMessageID: message.id
        )
        objects.insert(object, at: 0)
        return object.id
    }

    func updateObjectStatus(_ objectID: UUID, status: ObjectStatus) {
        guard let idx = objects.firstIndex(where: { $0.id == objectID }) else { return }
        objects[idx].status = status
    }

    func deskObjects(filter: ObjectStatus?) -> [EmotionalObject] {
        guard let filter else {
            return objects.filter { $0.status != .released }
        }
        return objects.filter { $0.status == filter }
    }

    private func inferEmotion(from text: String) -> EmotionTag {
        let lowered = text.lowercased()
        if lowered.contains("anxious") || lowered.contains("worry") { return .anxious }
        if lowered.contains("thanks") || lowered.contains("grateful") { return .grateful }
        if lowered.contains("reflect") || lowered.contains("think") { return .reflective }
        return .neutral
    }

    private func companionReply(for text: String) -> (text: String, emotion: EmotionTag) {
        switch toneMode {
        case .gentle:
            return ("Thank you for sharing. We can hold this moment together.", .comfort)
        case .calm:
            return ("I hear you. Let's take this one step at a time.", .reflective)
        case .playful:
            return ("Got it — I'm with you, and we'll untangle this softly ✨", .comfort)
        case .reflective:
            return ("What part of this feels most important to keep?", .reflective)
        }
    }
}
