import Foundation

enum ObjectStatus: String, CaseIterable, Codable {
    case pinned
    case folded
    case archived
    case released
}

enum EmotionTag: String, CaseIterable, Codable, Identifiable {
    case comfort
    case anxious
    case reflective
    case grateful
    case neutral

    var id: String { rawValue }
}

struct EmotionalObject: Identifiable, Codable {
    let id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var emotion: EmotionTag
    var status: ObjectStatus
    var sourceMessageID: UUID

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        createdAt: Date = .now,
        emotion: EmotionTag,
        status: ObjectStatus = .pinned,
        sourceMessageID: UUID
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.emotion = emotion
        self.status = status
        self.sourceMessageID = sourceMessageID
    }
}

struct ChatMessage: Identifiable {
    enum Role {
        case user
        case companion
    }

    let id: UUID
    let role: Role
    let text: String
    let createdAt: Date
    let emotionHint: EmotionTag

    init(
        id: UUID = UUID(),
        role: Role,
        text: String,
        createdAt: Date = .now,
        emotionHint: EmotionTag = .neutral
    ) {
        self.id = id
        self.role = role
        self.text = text
        self.createdAt = createdAt
        self.emotionHint = emotionHint
    }
}

enum MemoryMode: String, CaseIterable, Identifiable {
    case askBeforeSaving
    case saveImportantMoments
    case temporaryOnly

    var id: String { rawValue }
}

enum ToneMode: String, CaseIterable, Identifiable {
    case gentle
    case calm
    case playful
    case reflective

    var id: String { rawValue }
}
