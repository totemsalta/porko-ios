import Foundation

struct PayerInput: Equatable {
    var name: String
    var minutes: Int?
}

struct RankRow: Equatable, Identifiable {
    var id: String { "\(badge)-\(name)-\(minutes ?? -1)" }
    var name: String
    var minutes: Int?
    var badge: String

    var timeLabel: String { RankingTime.short(minutes: minutes) }
    var line: String { "\(badge) \(name) · \(timeLabel)" }
    var isPending: Bool { minutes == nil }
    var isFastest: Bool { badge == "🥇" }
}

enum RankingTime {
    static func short(minutes: Int?) -> String {
        guard let minutes else { return RankingCopy.stillThinking }
        let clamped = max(0, minutes)
        if clamped < 60 { return "\(clamped) min" }
        let hours = max(1, clamped / 60)
        return hours == 1 ? "1 h" : "\(hours) h"
    }
}

enum RankingBuilder {
    /// Pagaron primero, del más rápido al más lento. Quienes no pagaron van al final.
    static func rows(_ people: [PayerInput]) -> [RankRow] {
        let sorted = people.sorted { lhs, rhs in
            switch (lhs.minutes, rhs.minutes) {
            case let (left?, right?):
                if left != right { return left < right }
                return lhs.name < rhs.name
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                return lhs.name < rhs.name
            }
        }

        var paidIndex = 0
        return sorted.map { person in
            let badge: String
            if person.minutes == nil {
                badge = "🐢"
            } else {
                let medals = ["🥇", "🥈", "🥉"]
                badge = paidIndex < medals.count ? medals[paidIndex] : "⚡️"
                paidIndex += 1
            }
            return RankRow(name: person.name, minutes: person.minutes, badge: badge)
        }
    }
}
