import Foundation
import SwiftUI

@MainActor
@Observable
final class GlowUpViewModel {
    private let repository: any HabitRepository
    var habits: [Habit] = []
    private(set) var doneHabitIDs: Set<UUID> = []
    private(set) var today: Date = Date().dayStart

    init(repository: any HabitRepository) {
        self.repository = repository
        reload()
    }

    var totalCount: Int { habits.count }
    var completedCount: Int { doneHabitIDs.count }
    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    func reload() {
        today = Date().dayStart
        habits = repository.activeHabits()
        let checkIns = repository.checkIns(on: today)
        doneHabitIDs = Set(checkIns.filter(\.isDone).map(\.habitUUID))
    }

    func isDone(_ habit: Habit) -> Bool {
        doneHabitIDs.contains(habit.uuid)
    }

    func toggle(_ habit: Habit) {
        try? repository.toggleCheckIn(habit: habit, on: today)
        reload()
    }

    func add(name: String, icon: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? repository.addHabit(name: trimmed, icon: icon)
        reload()
    }

    func update(_ habit: Habit, name: String, icon: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? repository.updateHabit(habit, name: trimmed, icon: icon)
        reload()
    }

    func archive(_ habit: Habit) {
        try? repository.archive(habit)
        reload()
    }
}
