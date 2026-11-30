import Foundation

/// Cuenta de prueba en el iPhone. No es un login seguro: el día del backend, se borra.
final class MockAuthService: AuthService {
    private let defaults: UserDefaults
    private let usersKey = "porko.auth.users.v1"
    private let sessionKey = "porko.auth.session.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func currentSession() -> Session? {
        decode(Session.self, key: sessionKey)
    }

    func signUp(name: String, email: String, password: String) throws -> Session {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = Self.normalize(email)
        guard !cleanName.isEmpty else { throw AuthError.emptyName }
        guard Self.isValidEmail(cleanEmail) else { throw AuthError.invalidEmail }
        guard password.count >= 6 else { throw AuthError.shortPassword }

        var users = loadUsers()
        if users.contains(where: { $0.email == cleanEmail }) {
            throw AuthError.emailTaken
        }

        let user = StoredUser(
            id: UUID(),
            name: cleanName,
            email: cleanEmail,
            passwordDigest: Self.digest(password),
            isVerified: false
        )
        users.append(user)
        save(users)
        let session = user.session
        save(session)
        return session
    }

    func signIn(email: String, password: String) throws -> Session {
        let cleanEmail = Self.normalize(email)
        guard Self.isValidEmail(cleanEmail) else { throw AuthError.invalidEmail }
        guard let user = loadUsers().first(where: { $0.email == cleanEmail }) else {
            throw AuthError.unknownUser
        }
        guard user.passwordDigest == Self.digest(password) else {
            throw AuthError.wrongPassword
        }
        let session = user.session
        save(session)
        if !user.isVerified {
            throw AuthError.needsConfirmation
        }
        return session
    }

    func confirmEmail() throws -> Session {
        guard var session = currentSession() else { throw AuthError.unknownUser }
        var users = loadUsers()
        guard let index = users.firstIndex(where: { $0.id == session.userID }) else {
            throw AuthError.unknownUser
        }
        users[index].isVerified = true
        save(users)
        session.isVerified = true
        save(session)
        return session
    }

    func signOut() {
        defaults.removeObject(forKey: sessionKey)
    }

    private struct StoredUser: Codable {
        var id: UUID
        var name: String
        var email: String
        var passwordDigest: String
        var isVerified: Bool

        var session: Session {
            Session(userID: id, name: name, email: email, isVerified: isVerified)
        }
    }

    private func loadUsers() -> [StoredUser] {
        decode([StoredUser].self, key: usersKey) ?? []
    }

    private func save(_ users: [StoredUser]) {
        if let data = try? JSONEncoder().encode(users) {
            defaults.set(data, forKey: usersKey)
        }
    }

    private func save(_ session: Session) {
        if let data = try? JSONEncoder().encode(session) {
            defaults.set(data, forKey: sessionKey)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func normalize(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private static func isValidEmail(_ email: String) -> Bool {
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else { return false }
        return parts[1].contains(".") && !parts[1].hasPrefix(".") && !parts[1].hasSuffix(".")
    }

    /// No es un hash criptográfico. Solo evita dejar la contraseña en claro en UserDefaults.
    private static func digest(_ password: String) -> String {
        var hash: UInt64 = 5381
        for byte in password.utf8 {
            hash = ((hash << 5) &+ hash) &+ UInt64(byte)
        }
        return String(hash, radix: 16)
    }
}
