import Foundation
import SwiftData

@MainActor
final class SwiftDataMITRepository: MITRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func tasks(on date: Date) -> [MITTask] {
        let day = date.dayStart
        let descriptor = FetchDescriptor<MITTask>(
            predicate: #Predicate { $0.dueDate == day },
            sortBy: [SortDescriptor(\.order), SortDescriptor(\.createdAt)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func add(title: String, on date: Date) throws {
        let day = date.dayStart
        let existing = tasks(on: day)
        let nextOrder = (existing.map(\.order).max() ?? -1) + 1
        let task = MITTask(title: title, dueDate: day, order: nextOrder)
        context.insert(task)
        try context.save()
    }

    func toggleDone(_ task: MITTask) throws {
        task.isDone.toggle()
        task.updatedAt = .now
        task.syncedAt = nil
        try context.save()
    }

    func delete(_ task: MITTask) throws {
        context.delete(task)
        try context.save()
    }

    func reorder(_ tasks: [MITTask]) throws {
        for (index, task) in tasks.enumerated() {
            task.order = index
            task.updatedAt = .now
            task.syncedAt = nil
        }
        try context.save()
    }
}
