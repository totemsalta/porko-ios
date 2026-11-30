import AuthenticationServices
import Foundation
import UIKit

/// Checkout Pro. No confirma el pago en el cliente: eso lo hace el webhook del backend.
final class MercadoPagoPaymentService: NSObject, PaymentService, ASWebAuthenticationPresentationContextProviding {
    let backendBaseURL: URL
    let repository: any PorkoRepository
    private var session: ASWebAuthenticationSession?

    init(backendBaseURL: URL, repository: any PorkoRepository) {
        self.backendBaseURL = backendBaseURL
        self.repository = repository
    }

    func payShare(porkoID: UUID, participantID: UUID) async throws -> Porko {
        guard let initPoint = await requestInitPoint(porkoID: porkoID, participantID: participantID) else {
            throw PaymentError.notConfigured
        }
        defer { session = nil }
        let callback = try await openCheckout(initPoint: initPoint)
        // El redirect porko://pago no alcanza. El server tiene que ver el webhook.
        _ = await repository.detail(id: porkoID)
        _ = callback
        throw PaymentError.notConfirmedByBackend
    }

    /// INTEGRACIÓN REAL: GET {backend}/porkos/{id}/checkout?participant=
    /// y leer `init_point` del JSON. Hoy solo mira UserDefaults `porko.mp.backend`
    /// para poder abrir el browser en una prueba, sin secrets en el repo.
    private func requestInitPoint(porkoID: UUID, participantID: UUID) async -> URL? {
        let configured = UserDefaults.standard.string(forKey: "porko.mp.backend") ?? ""
        guard !configured.isEmpty, let base = URL(string: configured) else { return nil }
        let endpoint = base
            .appendingPathComponent("porkos")
            .appendingPathComponent(porkoID.uuidString)
            .appendingPathComponent("checkout")
        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "participant", value: participantID.uuidString)]
        return components?.url
    }

    private func openCheckout(initPoint: URL) async throws -> URL {
        let gate = ResumeOnce()
        return try await withCheckedThrowingContinuation { continuation in
            let session = ASWebAuthenticationSession(
                url: initPoint,
                callbackURLScheme: "porko"
            ) { url, error in
                gate.perform {
                    if let url {
                        continuation.resume(returning: url)
                    } else {
                        continuation.resume(throwing: error ?? PaymentError.cancelled)
                    }
                }
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = true
            self.session = session
            if !session.start() {
                gate.perform {
                    continuation.resume(throwing: PaymentError.failed("No se pudo abrir Mercado Pago."))
                }
            }
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            _ = session
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            return scenes.compactMap(\.keyWindow).first ?? UIWindow()
        }
    }
}

private final class ResumeOnce: @unchecked Sendable {
    private let lock = NSLock()
    private var done = false

    func perform(_ body: () -> Void) {
        lock.lock()
        if done {
            lock.unlock()
            return
        }
        done = true
        lock.unlock()
        body()
    }
}
