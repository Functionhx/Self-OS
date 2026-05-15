import Foundation
import SwiftData

@MainActor
final class SwiftDataSparkRepository: SparkRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func recent(limit: Int) -> [Spark] {
        var descriptor = FetchDescriptor<Spark>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return (try? context.fetch(descriptor)) ?? []
    }

    func add(content: String) throws {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let spark = Spark(content: trimmed)
        context.insert(spark)
        try context.save()
    }

    func delete(_ spark: Spark) throws {
        context.delete(spark)
        try context.save()
    }
}
