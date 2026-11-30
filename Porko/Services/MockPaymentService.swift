import Foundation

final class MockPaymentService: PaymentService {
    private let repository: any PorkoRepository

    init(repository: any PorkoRepository) {
        self.repository = repository
    }

    func payShare(porkoID: UUID, participantID: UUID) async throws -> Porko {
        try await Task.sleep(nanoseconds: 700_000_000)
        guard let porko = await repository.markPaid(porkoID: porkoID, participantID: participantID, at: Date()) else {
            throw PaymentError.failed("No encontramos tu parte.")
        }
        return porko
    }
}

enum PaymentServiceFactory {
    /// Hoy devuelve el mock. Para Mercado Pago, hacé que devuelva `mercadoPago(repository:)`.
    static func make(repository: any PorkoRepository) -> any PaymentService {
        MockPaymentService(repository: repository)
    }

    static func mercadoPago(repository: any PorkoRepository) -> any PaymentService {
        MercadoPagoPaymentService(
            backendBaseURL: URL(string: "https://api.porko.app")!,
            repository: repository
        )
    }
}
