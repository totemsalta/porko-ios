import Foundation
import Observation

enum DetailRoute: Hashable {
    case pay(UUID)
    case ranking(UUID)
    case reminders(UUID)
}

@MainActor
@Observable
final class PorkoDetailViewModel {
    let porkoID: UUID
    private let repository: any PorkoRepository

    var porko: Porko?
    var yourName = "Vos"
    var error: String?

    init(porkoID: UUID, repository: any PorkoRepository) {
        self.porkoID = porkoID
        self.repository = repository
    }

    func load(yourName: String) async {
        self.yourName = yourName
        porko = await repository.detail(id: porkoID)
        error = porko == nil ? "No encontramos ese Porko." : nil
    }

    func displayName(for participant: Participant) -> String {
        participant.isCurrentUser ? yourName : participant.name
    }

    var me: Participant? {
        porko?.participants.first(where: \.isCurrentUser)
    }

    var youStillOwe: Bool {
        guard let me else { return false }
        return me.paidAt == nil
    }
}
