import Foundation
import SwiftUI

@MainActor
@Observable
final class FocusViewModel {
    private let repository: any MITRepository
    var tasks: [MITTask] = []
    var draftTitle: String = ""
    private(set) var today: Date = Date().dayStart

    init(repository: any MITRepository) {
        self.repository = repository
        reload()
    }

    var completedCount: Int { tasks.filter(\.isDone).count }
    var totalCount: Int { tasks.count }

    func reload() {
        today = Date().dayStart
        tasks = repository.tasks(on: today)
    }

    func addDraft() {
        let trimmed = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? repository.add(title: trimmed, on: today)
        draftTitle = ""
        reload()
    }

    func toggle(_ task: MITTask) {
        try? repository.toggleDone(task)
        reload()
    }

    func delete(_ task: MITTask) {
        try? repository.delete(task)
        reload()
    }
}
