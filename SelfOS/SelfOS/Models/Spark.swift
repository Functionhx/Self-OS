import Foundation
import SwiftData

@Model
final class Spark {
    var uuid: UUID
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var syncedAt: Date?

    init(
        uuid: UUID = UUID(),
        content: String,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        syncedAt: Date? = nil
    ) {
        self.uuid = uuid
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.syncedAt = syncedAt
    }
}
