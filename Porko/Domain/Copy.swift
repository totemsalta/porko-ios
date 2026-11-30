import Foundation

/// Copy de producto, en rioplatense. Los tests fijan estas frases.
enum AuthCopy {
    static let signUpTitle = "Sumate a Porko 🐷"
    static let signUpSubtitle = "Juntá plata con tus amigos sin perseguir a nadie."
    static let nameField = "Tu nombre"
    static let emailField = "Tu mail"
    static let passwordField = "Creá una contraseña"
    static let signUpButton = "Crear mi cuenta"
    static let goToLogin = "¿Ya tenés cuenta? Entrá"
    static let confirm = "Te mandamos un mail. Tocá el link y listo."
    static let loginTitle = "Entrá a Porko"
    static let loginPassword = "Tu contraseña"
    static let loginButton = "Entrar"
    static let goToSignUp = "¿No tenés cuenta? Sumate"
}

enum NotificationCopy {
    static func pushFriendPaid(name: String, remaining: Int) -> String {
        "💸 \(name) ya puso en el Porko. Faltan \(remaining)."
    }

    static func inAppFriendPaid(name: String, minutes: Int) -> String {
        "\(name) pagó en \(spoken(minutes)). ¡Un rayo! ⚡"
    }

    /// Frase larga para el cartel in-app. El ranking usa la forma corta.
    static func spoken(_ minutes: Int) -> String {
        if minutes <= 1 { return "1 minuto" }
        if minutes < 60 { return "\(minutes) minutos" }
        let hours = max(1, minutes / 60)
        return hours == 1 ? "1 hora" : "\(hours) horas"
    }
}

enum ReminderCopy {
    static func message(level: Int, amountARS: Int) -> String {
        switch level {
        case 1:
            return "Ey, el chanchito tiene hambre 🐷 Te falta poner \(Money.format(amountARS))."
        case 2:
            return "Sos el último que falta. No lo dejes con la panza vacía 👇"
        default:
            return "Hoy cierra el Porko. ¿Ponés o te ponemos? 😅"
        }
    }

    static let whatsAppButton = "Recordarle por WhatsApp"
}

enum WhatsAppCopy {
    static func reminder(slug: String) -> String {
        "¡Hola! Te falta tu parte del Porko 🐷 Pagala acá: porko.app/p/\(slug)"
    }

    static func invite(title: String, share: String, slug: String) -> String {
        "¡Hola! Armemos un Porko: \(title). Te toca \(share). Sumate acá: porko.app/p/\(slug)"
    }
}

enum RankingCopy {
    static let title = "Los más rápidos del Porko"
    static let stillThinking = "todavía pensando…"
}

enum PayCopy {
    static let button = "Pagar mi parte"
    static let screenTitle = "Pagá tu parte"
    static let success = "¡Listo! Ya pusiste lo tuyo 🙌"
}

enum HomeCopy {
    static let title = "Tus Porkos"
    static let create = "Armar un Porko"
}
