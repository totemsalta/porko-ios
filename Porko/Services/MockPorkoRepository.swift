import Foundation

final class MockPorkoRepository: PorkoRepository {
    private let defaults: UserDefaults
    private let storageKey = "porko.porkos.v1"
    private var porkos: [Porko]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([Porko].self, from: data),
           !saved.isEmpty {
            porkos = saved
        } else {
            porkos = Self.makeSeed()
            if let data = try? JSONEncoder().encode(porkos) {
                defaults.set(data, forKey: storageKey)
            }
        }
    }

    func list() async -> [Porko] { porkos }

    func detail(id: UUID) async -> Porko? {
        porkos.first { $0.id == id }
    }

    func create(_ draft: NewPorko) async -> Porko {
        let slug = Slug.make(title: draft.title, existing: Set(porkos.map(\.slug)))
        let me = Participant(id: UUID(), name: draft.creatorName, isCurrentUser: true, paidAt: nil)
        let friends = draft.friendNames.map {
            Participant(id: UUID(), name: $0, isCurrentUser: false, paidAt: nil)
        }
        let porko = Porko(
            id: UUID(),
            slug: slug,
            title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
            emoji: draft.emoji,
            tint: draft.tint,
            shareAmount: draft.shareAmount,
            eventDate: draft.eventDate,
            createdAt: Date(),
            participants: [me] + friends
        )
        porkos.insert(porko, at: 0)
        persist()
        return porko
    }

    func markPaid(porkoID: UUID, participantID: UUID, at: Date) async -> Porko? {
        guard let porkoIndex = porkos.firstIndex(where: { $0.id == porkoID }) else { return nil }
        guard let personIndex = porkos[porkoIndex].participants.firstIndex(where: { $0.id == participantID }) else {
            return nil
        }
        porkos[porkoIndex].participants[personIndex].paidAt = at
        persist()
        return porkos[porkoIndex]
    }

    func resetToSeed() async {
        defaults.removeObject(forKey: storageKey)
        porkos = Self.makeSeed()
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(porkos) {
            defaults.set(data, forKey: storageKey)
        }
    }

    private static func makeSeed() -> [Porko] {
        let now = Date()
        let asadoCreated = now.addingTimeInterval(-2 * 3600)
        let regaloCreated = now.addingTimeInterval(-5 * 3600)
        let viajeCreated = now.addingTimeInterval(-6 * 3600)

        let asado = Porko(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            slug: "asado-fin-de-ano",
            title: "Asado de fin de año",
            emoji: "🥩",
            tint: "green",
            shareAmount: 12500,
            eventDate: PorkoDates.upcoming(month: 12, day: 19),
            createdAt: asadoCreated,
            participants: [
                paid("Juan", "11111111-1111-1111-1111-111111111001", minutes: 4, created: asadoCreated),
                paid("Meli", "11111111-1111-1111-1111-111111111002", minutes: 12, created: asadoCreated),
                paid("Tomi", "11111111-1111-1111-1111-111111111003", minutes: 60, created: asadoCreated),
                unpaid("Fran", "11111111-1111-1111-1111-111111111004"),
                unpaid("Vos", "11111111-1111-1111-1111-111111111005", current: true)
            ]
        )

        let regalo = Porko(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            slug: "regalo-caro",
            title: "Regalo para Caro",
            emoji: "🎁",
            tint: "coral",
            shareAmount: 8500,
            eventDate: PorkoDates.upcoming(month: 12, day: 12, hour: 18),
            createdAt: regaloCreated,
            participants: [
                paid("Sofi", "22222222-2222-2222-2222-222222222001", minutes: 8, created: regaloCreated),
                paid("Luli", "22222222-2222-2222-2222-222222222002", minutes: 45, created: regaloCreated),
                unpaid("Nico", "22222222-2222-2222-2222-222222222003"),
                unpaid("Vos", "22222222-2222-2222-2222-222222222004", current: true)
            ]
        )

        let viaje = Porko(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            slug: "escapada-cafayate",
            title: "Escapada a Cafayate",
            emoji: "🏔️",
            tint: "teal",
            shareAmount: 23000,
            eventDate: PorkoDates.upcoming(month: 1, day: 8, hour: 9),
            createdAt: viajeCreated,
            participants: [
                paid("Marti", "33333333-3333-3333-3333-333333333001", minutes: 6, created: viajeCreated),
                paid("Pedro", "33333333-3333-3333-3333-333333333002", minutes: 30, created: viajeCreated),
                paid("Vos", "33333333-3333-3333-3333-333333333003", minutes: 90, created: viajeCreated, current: true),
                paid("Cami", "33333333-3333-3333-3333-333333333004", minutes: 180, created: viajeCreated)
            ]
        )

        return [asado, regalo, viaje]
    }

    private static func paid(
        _ name: String,
        _ id: String,
        minutes: Int,
        created: Date,
        current: Bool = false
    ) -> Participant {
        Participant(
            id: UUID(uuidString: id)!,
            name: name,
            isCurrentUser: current,
            paidAt: created.addingTimeInterval(Double(minutes) * 60)
        )
    }

    private static func unpaid(_ name: String, _ id: String, current: Bool = false) -> Participant {
        Participant(id: UUID(uuidString: id)!, name: name, isCurrentUser: current, paidAt: nil)
    }
}
