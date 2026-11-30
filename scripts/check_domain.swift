import Foundation

func expect(_ condition: Bool, _ message: String) {
    if !condition {
        fputs("FAIL \(message)\n", stderr)
        exit(1)
    }
}

@main
struct DomainCheck {
    static func main() {
        run()
    }
}

private func run() {
expect(Money.format(12500) == "$12.500", "12500")
expect(Money.format(1000) == "$1.000", "1000")
expect(Money.format(999) == "$999", "999")
expect(Money.format(1_000_000) == "$1.000.000", "million")
expect(Money.format(0) == "$0", "zero")

expect(
    ReminderCopy.message(level: 1, amountARS: 12500) == "Ey, el chanchito tiene hambre 🐷 Te falta poner $12.500.",
    "reminder 1"
)
expect(
    ReminderCopy.message(level: 2, amountARS: 12500) == "Sos el último que falta. No lo dejes con la panza vacía 👇",
    "reminder 2"
)
expect(
    ReminderCopy.message(level: 3, amountARS: 1) == "Hoy cierra el Porko. ¿Ponés o te ponemos? 😅",
    "reminder 3"
)
expect(
    NotificationCopy.pushFriendPaid(name: "Juan", remaining: 3) == "💸 Juan ya puso en el Porko. Faltan 3.",
    "push"
)
expect(
    NotificationCopy.inAppFriendPaid(name: "Juan", minutes: 4) == "Juan pagó en 4 minutos. ¡Un rayo! ⚡",
    "in-app"
)
expect(
    WhatsAppCopy.reminder(slug: "asado-fin-de-ano") == "¡Hola! Te falta tu parte del Porko 🐷 Pagala acá: porko.app/p/asado-fin-de-ano",
    "whatsapp"
)
expect(AuthCopy.signUpTitle == "Sumate a Porko 🐷", "signup title")
expect(AuthCopy.signUpSubtitle == "Juntá plata con tus amigos sin perseguir a nadie.", "signup sub")
expect(AuthCopy.nameField == "Tu nombre", "name")
expect(AuthCopy.emailField == "Tu mail", "mail")
expect(AuthCopy.passwordField == "Creá una contraseña", "password")
expect(AuthCopy.signUpButton == "Crear mi cuenta", "button")
expect(AuthCopy.goToLogin == "¿Ya tenés cuenta? Entrá", "login link")
expect(AuthCopy.confirm == "Te mandamos un mail. Tocá el link y listo.", "confirm")
expect(RankingCopy.title == "Los más rápidos del Porko", "ranking title")
expect(Slug.slugify("Asado de fin de año") == "asado-de-fin-de-ano", "slug")

let created = Date(timeIntervalSince1970: 1_700_000_000)
let juan = Participant(
    id: UUID(),
    name: "Juan",
    isCurrentUser: false,
    paidAt: created.addingTimeInterval(4 * 60)
)
let tomi = Participant(
    id: UUID(),
    name: "Tomi",
    isCurrentUser: false,
    paidAt: created.addingTimeInterval(60 * 60)
)
let fran = Participant(id: UUID(), name: "Fran", isCurrentUser: false, paidAt: nil)
expect(juan.minutesToPay(since: created) == 4, "4 min")
expect(tomi.minutesToPay(since: created) == 60, "60 min")
expect(fran.minutesToPay(since: created) == nil, "fran")

let rows = RankingBuilder.rows([
    PayerInput(name: "Fran", minutes: nil),
    PayerInput(name: "Tomi", minutes: 60),
    PayerInput(name: "Juan", minutes: 4),
    PayerInput(name: "Meli", minutes: 12),
    PayerInput(name: "Pablo", minutes: nil),
])
expect(rows.map(\.line) == [
    "🥇 Juan · 4 min",
    "🥈 Meli · 12 min",
    "🥉 Tomi · 1 h",
    "🐢 Fran · todavía pensando…",
    "🐢 Pablo · todavía pensando…",
], "ranking rows \(rows.map(\.line))")

print("OK")
}
