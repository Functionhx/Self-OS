import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class AppEnvironment {
    let modelContainer: ModelContainer
    let mitRepository: any MITRepository
    let habitRepository: any HabitRepository
    let sparkRepository: any SparkRepository

    init() {
        let schema = Schema([
            MITTask.self,
            Habit.self,
            HabitCheckIn.self,
            Spark.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
        let context = ModelContext(modelContainer)
        self.mitRepository = SwiftDataMITRepository(context: context)
        self.habitRepository = SwiftDataHabitRepository(context: context)
        self.sparkRepository = SwiftDataSparkRepository(context: context)
    }
}
