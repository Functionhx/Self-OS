import Foundation
import SwiftData

@MainActor
final class SwiftDataHabitRepository: HabitRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func activeHabits() -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { $0.isArchived == false },
            sortBy: [SortDescriptor(\.order), SortDescriptor(\.createdAt)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func addHabit(name: String, icon: String) throws {
        let existing = activeHabits()
        let nextOrder = (existing.map(\.order).max() ?? -1) + 1
        let habit = Habit(name: name, iconSystemName: icon, order: nextOrder)
        context.insert(habit)
        try context.save()
    }

    func updateHabit(_ habit: Habit, name: String, icon: String) throws {
        habit.name = name
        habit.iconSystemName = icon
        habit.updatedAt = .now
        habit.syncedAt = nil
        try context.save()
    }

    func archive(_ habit: Habit) throws {
        habit.isArchived = true
        habit.updatedAt = .now
        habit.syncedAt = nil
        try context.save()
    }

    func checkIns(on date: Date) -> [HabitCheckIn] {
        let day = date.dayStart
        let descriptor = FetchDescriptor<HabitCheckIn>(
            predicate: #Predicate { $0.date == day }
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func toggleCheckIn(habit: Habit, on date: Date) throws {
        let day = date.dayStart
        let habitID = habit.uuid
        let descriptor = FetchDescriptor<HabitCheckIn>(
            predicate: #Predicate { $0.habitUUID == habitID && $0.date == day }
        )
        if let existing = try context.fetch(descriptor).first {
            existing.isDone.toggle()
            existing.updatedAt = .now
            existing.syncedAt = nil
        } else {
            let checkIn = HabitCheckIn(habitUUID: habitID, date: day, isDone: true)
            context.insert(checkIn)
        }
        try context.save()
    }
}
