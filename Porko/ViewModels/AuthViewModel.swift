import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    enum Mode: Equatable {
        case signUp
        case login
    }

    var mode: Mode = .signUp
    var name = ""
    var email = ""
    var password = ""
    var error: String?
    var isBusy = false

    func toggleMode() {
        mode = mode == .signUp ? .login : .signUp
        error = nil
    }

    func submit(model: AppModel) async {
        error = nil
        isBusy = true
        defer { isBusy = false }
        do {
            switch mode {
            case .signUp:
                try model.signUp(name: name, email: email, password: password)
            case .login:
                try model.signIn(email: email, password: password)
            }
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? "No se pudo entrar."
        }
    }
}
