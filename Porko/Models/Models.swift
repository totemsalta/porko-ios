import Foundation

struct Session: Codable, Equatable {
    var userID: UUID
    var name: String
    var email: String
    var isVerified: Bool
}

struct Participant: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var isCurrentUser: Bool
    var paidAt: Date?

    func minutesToPay(since createdAt: Date) -> Int? {
        guard let paidAt else { return nil }
        let seconds = paidAt.timeIntervalSince(createdAt)
        return max(0, Int((seconds / 60).rounded()))
    }
}

struct Porko: Codable, Identifiable, Equatable {
    var id: UUID
    var slug: String
    var title: String
    var emoji: String
    var tint: String
    var shareAmount: Int
    var eventDate: Date
    var createdAt: Date
    var participants: [Participant]

    var paidCount: Int { participants.filter { $0.paidAt != nil }.count }
    var targetAmount: Int { shareAmount * max(participants.count, 1) }
    var collected: Int { shareAmount * paidCount }

    var progress: Double {
        guard !participants.isEmpty else { return 0 }
        return Double(paidCount) / Double(participants.count)
    }

    var isComplete: Bool { !participants.isEmpty && paidCount == participants.count }

    func participant(isCurrentUser: Bool) -> Participant? {
        participants.first { $0.isCurrentUser == isCurrentUser }
    }

    var othersWhoOwe: [Participant] {
        participants.filter { !$0.isCurrentUser && $0.paidAt == nil }
    }
}

struct NewPorko: Equatable {
    var title: String
    var emoji: String
    var tint: String
    var shareAmount: Int
    var eventDate: Date
    var friendNames: [String]
    var creatorName: String
}
