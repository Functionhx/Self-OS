import Foundation
import SwiftData

@Model
final class MITTask {
    var uuid: UUID
    var title: String
    var isDone: Bool
    var dueDate: Date
    var order: Int
    var createdAt: Date
    var updatedAt: Date
    var syncedAt: Date?

    init(
        uuid: UUID = UUID(),
        title: String,
        isDone: Bool = false,
        dueDate: Date,
        order: Int = 0,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        syncedAt: Date? = nil
    ) {
        self.uuid = uuid
        self.title = title
        self.isDone = isDone
        self.dueDate = dueDate
        self.order = order
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.syncedAt = syncedAt
    }
}
