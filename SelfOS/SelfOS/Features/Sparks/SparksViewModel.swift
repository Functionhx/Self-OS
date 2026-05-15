import Foundation
import SwiftUI

@MainActor
@Observable
final class SparksViewModel {
    private let repository: any SparkRepository
    private let displayLimit: Int

    var sparks: [Spark] = []
    var draft: String = ""

    init(repository: any SparkRepository, displayLimit: Int = 20) {
        self.repository = repository
        self.displayLimit = displayLimit
        reload()
    }

    func reload() {
        sparks = repository.recent(limit: displayLimit)
    }

    func saveDraft() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? repository.add(content: trimmed)
        draft = ""
        reload()
    }

    func delete(_ spark: Spark) {
        try? repository.delete(spark)
        reload()
    }
}
