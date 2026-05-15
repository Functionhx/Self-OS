import Foundation

protocol SparkRepository {
    func recent(limit: Int) -> [Spark]
    func add(content: String) throws
    func delete(_ spark: Spark) throws
}
