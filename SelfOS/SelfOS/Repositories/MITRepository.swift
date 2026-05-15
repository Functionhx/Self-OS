import Foundation

protocol MITRepository {
    func tasks(on date: Date) -> [MITTask]
    func add(title: String, on date: Date) throws
    func toggleDone(_ task: MITTask) throws
    func delete(_ task: MITTask) throws
    func reorder(_ tasks: [MITTask]) throws
}
