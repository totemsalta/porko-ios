import Foundation
import Observation

@MainActor
@Observable
final class CreatePorkoViewModel {
    struct Occasion: Identifiable, Equatable {
        var id: String { label }
        var emoji: String
        var tint: String
        var label: String
    }

    static let occasions: [Occasion] = [
        Occasion(emoji: "🥩", tint: "coral", label: "Asado"),
        Occasion(emoji: "🎁", tint: "yellow", label: "Regalo"),
        Occasion(emoji: "✈️", tint: "teal", label: "Viaje")
    ]

    var title = ""
    var emoji = "🥩"
    var tint = "coral"
    var shareText = ""
    var friendsText = ""
    var eventDate = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    var error: String?
    var isBusy = false

    var shareAmount: Int { Int(shareText) ?? 0 }

    var friendNames: [String] {
        friendsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var peopleCount: Int { friendNames.count + 1 }
    var targetAmount: Int { shareAmount * peopleCount }

    func select(_ occasion: Occasion) {
        emoji = occasion.emoji
        tint = occasion.tint
    }

    func submit(creatorName: String, repository: any PorkoRepository) async -> UUID? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            error = "Ponele un motivo."
            return nil
        }
        if shareAmount <= 0 {
            error = "El aporte tiene que ser mayor a cero."
            return nil
        }
        if friendNames.count > 20 {
            error = "Hasta 20 amigos. Después se arma otro Porko."
            return nil
        }
        error = nil
        isBusy = true
        defer { isBusy = false }
        let draft = NewPorko(
            title: trimmed,
            emoji: emoji,
            tint: tint,
            shareAmount: shareAmount,
            eventDate: eventDate,
            friendNames: friendNames,
            creatorName: creatorName
        )
        let porko = await repository.create(draft)
        return porko.id
    }
}
