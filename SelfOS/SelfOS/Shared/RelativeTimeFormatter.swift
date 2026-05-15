import Foundation

enum RelativeTimeFormatter {
    private static let formatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        f.locale = Locale.current
        return f
    }()

    static func string(from date: Date, relativeTo reference: Date = .now) -> String {
        formatter.localizedString(for: date, relativeTo: reference)
    }
}
