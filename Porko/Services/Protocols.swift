import Foundation

// INTEGRACIÓN REAL
//
// AuthService
//   Hoy: MockAuthService guarda la cuenta en UserDefaults de este iPhone.
//   Falta: backend (alta, hash de verdad, mail de confirmación, sesión).
//   El link del mail tiene que abrir porko://confirmar
//   o un universal link https://porko.app/confirmar.
//
// PorkoRepository
//   Hoy: memoria + UserDefaults.
//   Falta: API. El webhook de Mercado Pago marca "pagó" en el server
//   y empuja el cambio (APNs). La app recarga el Porko.
//
// PaymentService
//   Hoy: MockPaymentService marca pagado en el acto. No se cobra nada.
//   Falta: MercadoPagoPaymentService + backend.
//     1. El backend crea una preferencia de Checkout Pro (marketplace).
//     2. La app abre ASWebAuthenticationSession con el init_point.
//     3. Mercado Pago vuelve a porko://pago.
//     4. El webhook (firma de MP; el secret vive solo en el server) confirma.
//   No pongas access token ni client secret en la app.
//   Para apuntar el browser a un backend de prueba:
//   UserDefaults "porko.mp.backend" = "https://tu-api". Igual no marca pagado
//   hasta que el server lo diga.
//
// NotificationService
//   Hoy: notificaciones locales con UserNotifications.
//   Falta: capability Push Notifications, key .p8 en el server (nunca en el repo)
//   y el device token. RemotePushTokenStore es el gancho.
//   No llamamos registerForRemoteNotifications: sin el entitlement,
//   el Archive pediría un perfil con Push antes de tiempo.

protocol AuthService: AnyObject {
    func currentSession() -> Session?
    func signUp(name: String, email: String, password: String) throws -> Session
    func signIn(email: String, password: String) throws -> Session
    func confirmEmail() throws -> Session
    func signOut()
}

protocol PorkoRepository: AnyObject {
    func list() async -> [Porko]
    func detail(id: UUID) async -> Porko?
    func create(_ draft: NewPorko) async -> Porko
    func markPaid(porkoID: UUID, participantID: UUID, at: Date) async -> Porko?
    func resetToSeed() async
}

protocol PaymentService: AnyObject {
    func payShare(porkoID: UUID, participantID: UUID) async throws -> Porko
}

protocol NotificationService: AnyObject {
    func requestPermission() async -> Bool
    func isAuthorized() async -> Bool
    func notifyFriendPaid(name: String, minutes: Int, remaining: Int) async
    func scheduleReminders(porkoID: UUID, shareAmount: Int, eventDate: Date, demo: Bool) async -> Bool
}

/// INTEGRACIÓN APNs. La key .p8 se queda en el servidor.
protocol RemotePushTokenStore: AnyObject {
    func register(deviceTokenHex: String) async
}

enum AuthError: LocalizedError {
    case emptyName
    case invalidEmail
    case shortPassword
    case emailTaken
    case unknownUser
    case wrongPassword
    case needsConfirmation

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Poné tu nombre."
        case .invalidEmail:
            return "Ese mail no parece válido."
        case .shortPassword:
            return "La contraseña tiene que tener al menos 6 caracteres."
        case .emailTaken:
            return "Ese mail ya tiene cuenta. Entrá."
        case .unknownUser:
            return "No encontramos esa cuenta. Creá una primero."
        case .wrongPassword:
            return "La contraseña no coincide."
        case .needsConfirmation:
            return "Falta confirmar el mail."
        }
    }
}

enum PaymentError: LocalizedError {
    case notConfigured
    case notConfirmedByBackend
    case cancelled
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Mercado Pago todavía no está conectado a un servidor."
        case .notConfirmedByBackend:
            return "El navegador volvió, pero falta la confirmación del servidor."
        case .cancelled:
            return "Cancelaste el pago."
        case .failed(let message):
            return message
        }
    }
}
