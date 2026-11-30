import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private let repository: any PorkoRepository

    var porkos: [Porko] = []
    var isLoading = true

    init(repository: any PorkoRepository) {
        self.repository = repository
    }

    func load() async {
        isLoading = porkos.isEmpty
        porkos = await repository.list()
        isLoading = false
    }

    var collected: Int {
        porkos.reduce(0) { $0 + $1.collected }
    }

    var missing: Int {
        porkos.reduce(0) { sum, porko in
            guard let me = porko.participants.first(where: \.isCurrentUser), me.paidAt == nil else {
                return sum
            }
            return sum + porko.shareAmount
        }
    }
}
