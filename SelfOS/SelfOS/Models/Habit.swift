import Foundation
import SwiftData

@Model
final class Habit {
    var uuid: UUID
    var name: String
    var iconSystemName: String
    var order: Int
    var isArchived: Bool
    var createdAt: Date
    var updatedAt: Date
    var syncedAt: Date?

    init(
        uuid: UUID = UUID(),
        name: String,
        iconSystemName: String,
        order: Int = 0,
        isArchived: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        syncedAt: Date? = nil
    ) {
        self.uuid = uuid
        self.name = name
        self.iconSystemName = iconSystemName
        self.order = order
        self.isArchived = isArchived
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.syncedAt = syncedAt
    }
}
