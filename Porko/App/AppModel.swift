import Foundation
import Observation

enum Gate: Equatable {
    case splash
    case auth
    case confirm
    case home
}

struct InAppNotice: Identifiable, Equatable {
    let id: UUID
    let text: String
    let footnote: String?

    init(text: String, footnote: String? = nil) {
        id = UUID()
        self.text = text
        self.footnote = footnote
    }
}

@MainActor
@Observable
final class AppModel {
    let auth: any AuthService
    let repository: any PorkoRepository
    let payments: any PaymentService
    let notifications: any NotificationService
    let pushTokens: any RemotePushTokenStore
    let homeVM: HomeViewModel

    var session: Session?
    var gate: Gate = .splash
    var inAppNotice: InAppNotice?

    private var didLeaveSplash = false

    init() {
        let auth = MockAuthService()
        let repository = MockPorkoRepository()
        let notifications = LocalNotificationService()
        self.auth = auth
        self.repository = repository
        self.notifications = notifications
        self.pushTokens = UnconfiguredPushTokenStore()
        self.payments = PaymentServiceFactory.make(repository: repository)
        self.homeVM = HomeViewModel(repository: repository)
        self.session = auth.currentSession()
    }

    func finishSplash() async {
        guard gate == .splash, !didLeaveSplash else { return }
        didLeaveSplash = true
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        await pushTokens.register(deviceTokenHex: "")
        if let session, session.isVerified {
            self.session = session
            gate = .home
            await homeVM.load()
        } else if session != nil {
            gate = .confirm
        } else {
            gate = .auth
        }
    }

    func signUp(name: String, email: String, password: String) throws {
        session = try auth.signUp(name: name, email: email, password: password)
        gate = .confirm
    }

    func signIn(email: String, password: String) throws {
        do {
            session = try auth.signIn(email: email, password: password)
            gate = .home
            Task { await homeVM.load() }
        } catch AuthError.needsConfirmation {
            session = auth.currentSession()
            gate = .confirm
        }
    }

    func confirmEmail() throws {
        session = try auth.confirmEmail()
        gate = .home
        Task { await homeVM.load() }
    }

    func signOut() {
        auth.signOut()
        session = nil
        gate = .auth
    }

    func resetPorkos() async {
        await repository.resetToSeed()
        await homeVM.load()
    }

    func handle(url: URL) {
        guard url.scheme == "porko", url.host == "confirmar", gate == .confirm else { return }
        try? confirmEmail()
    }

    func showFriendPaid(name: String, minutes: Int, remaining: Int) async {
        let granted = await notifications.requestPermission()
        let footnote = granted
            ? nil
            : "El cartel de acá adentro ya está. Para la push, activá los avisos en Ajustes."
        let notice = InAppNotice(
            text: NotificationCopy.inAppFriendPaid(name: name, minutes: minutes),
            footnote: footnote
        )
        inAppNotice = notice
        if granted {
            await notifications.notifyFriendPaid(name: name, minutes: minutes, remaining: remaining)
        }
        try? await Task.sleep(nanoseconds: 6_000_000_000)
        if inAppNotice?.id == notice.id {
            inAppNotice = nil
        }
    }

    func scheduleReminders(for porko: Porko, demo: Bool) async -> Bool {
        await notifications.scheduleReminders(
            porkoID: porko.id,
            shareAmount: porko.shareAmount,
            eventDate: porko.eventDate,
            demo: demo
        )
    }

    var yourName: String {
        let name = session?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "Vos" : name
    }

    var firstName: String {
        yourName.split(separator: " ").first.map(String.init) ?? yourName
    }
}
