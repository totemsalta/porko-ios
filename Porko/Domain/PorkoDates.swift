import Foundation

enum PorkoDates {
    static var argentina: TimeZone {
        TimeZone(identifier: "America/Argentina/Buenos_Aires") ?? .current
    }

    static func upcoming(month: Int, day: Int, hour: Int = 21) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = argentina
        let now = Date()
        let year = calendar.component(.year, from: now)
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.timeZone = argentina
        let thisYear = calendar.date(from: components) ?? now
        if thisYear > now { return thisYear }
        components.year = year + 1
        return calendar.date(from: components) ?? thisYear
    }

    static func pretty(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = argentina
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_AR")
        formatter.timeZone = argentina
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: Date())
        formatter.dateFormat = sameYear ? "d 'de' MMMM" : "d 'de' MMMM yyyy"
        return formatter.string(from: date)
    }
}
