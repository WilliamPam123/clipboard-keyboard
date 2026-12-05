import Foundation

struct ClipItem: Codable, Identifiable, Hashable {
    let id: UUID
    let text: String
    let createdAt: Date
    let isFavorite: Bool

    init(
        id: UUID = UUID(),
        text: String,
        createdAt: Date = Date(),
        isFavorite: Bool = false
    ) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }
}

struct StoredClips: Codable {
    var history: [ClipItem] = []
    var favorites: [ClipItem] = []
}
