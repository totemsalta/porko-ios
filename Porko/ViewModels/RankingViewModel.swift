import Foundation
import Observation

@MainActor
@Observable
final class RankingViewModel {
    var rows: [RankRow] = []
    var porkoTitle = ""

    func load(porko: Porko, yourName: String) {
        porkoTitle = porko.title
        let people = porko.participants.map { participant in
            PayerInput(
                name: participant.isCurrentUser ? yourName : participant.name,
                minutes: participant.minutesToPay(since: porko.createdAt)
            )
        }
        rows = RankingBuilder.rows(people)
    }
}
