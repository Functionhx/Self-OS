import Foundation
import SwiftData

@Model
final class HabitCheckIn {
    var uuid: UUID
    var habitUUID: UUID
    var date: Date
    var isDone: Bool
    var updatedAt: Date
    var syncedAt: Date?

    init(
        uuid: UUID = UUID(),
        habitUUID: UUID,
        date: Date,
        isDone: Bool = false,
        updatedAt: Date = .now,
        syncedAt: Date? = nil
    ) {
        self.uuid = uuid
        self.habitUUID = habitUUID
        self.date = date
        self.isDone = isDone
        self.updatedAt = updatedAt
        self.syncedAt = syncedAt
    }
}
