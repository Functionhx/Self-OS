import Foundation

extension Date {
    var dayStart: Date {
        Calendar.current.startOfDay(for: self)
    }
}
