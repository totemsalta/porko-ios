import Foundation
import Observation

enum PayPhase: Equatable {
    case review
    case confirming
    case success
    case failed(String)
}

@MainActor
@Observable
final class PayShareViewModel {
    let porkoID: UUID
    private let payments: any PaymentService
    private let repository: any PorkoRepository

    var porko: Porko?
    var phase: PayPhase = .review

    init(porkoID: UUID, payments: any PaymentService, repository: any PorkoRepository) {
        self.porkoID = porkoID
        self.payments = payments
        self.repository = repository
    }

    var me: Participant? {
        porko?.participants.first(where: \.isCurrentUser)
    }

    func load() async {
        porko = await repository.detail(id: porkoID)
        if me?.paidAt != nil, phase != .success {
            phase = .success
        }
    }

    func confirm() async {
        guard let me, me.paidAt == nil else { return }
        phase = .confirming
        do {
            porko = try await payments.payShare(porkoID: porkoID, participantID: me.id)
            phase = .success
        } catch is CancellationError {
            phase = .review
        } catch {
            phase = .failed((error as? LocalizedError)?.errorDescription ?? "No se pudo pagar.")
        }
    }
}
