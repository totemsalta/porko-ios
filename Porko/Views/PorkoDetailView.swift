import Observation
import SwiftUI

struct DetailHost: View {
    @Environment(AppModel.self) private var model
    let porkoID: UUID
    @State private var vm: PorkoDetailViewModel? = nil

    var body: some View {
        Group {
            if let vm {
                PorkoDetailView(vm: vm)
            } else {
                ProgressView()
                    .tint(PorkoColor.green)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task { await bootstrap() }
        .navigationDestination(for: DetailRoute.self) { route in
            switch route {
            case .pay(let id):
                PayShareView(porkoID: id) {
                    Task { await reload() }
                }
            case .ranking(let id):
                RankingScreen(porkoID: id)
            case .reminders(let id):
                RemindersScreen(porkoID: id)
            }
        }
    }

    private func bootstrap() async {
        if vm == nil {
            vm = PorkoDetailViewModel(porkoID: porkoID, repository: model.repository)
        }
        await reload()
    }

    private func reload() async {
        await vm?.load(yourName: model.yourName)
        await model.homeVM.load()
    }
}

struct PorkoDetailView: View {
    @Environment(AppModel.self) private var model
    @Bindable var vm: PorkoDetailViewModel

    var body: some View {
        Group {
            if let porko = vm.porko {
                content(porko)
            } else if let error = vm.error {
                Text(error)
                    .foregroundStyle(PorkoColor.coral)
                    .porkoScreen()
            } else {
                ProgressView().tint(PorkoColor.green).porkoScreen()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(PorkoColor.cream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private func content(_ porko: Porko) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header(porko)
                if vm.youStillOwe {
                    NavigationLink(value: DetailRoute.pay(porko.id)) {
                        Text(PayCopy.button)
                    }
                    .buttonStyle(PorkoPrimaryButtonStyle())
                    .tint(PorkoColor.night)
                } else {
                    paidBanner
                }
                participants(porko)
                NavigationLink(value: DetailRoute.ranking(porko.id)) {
                    rowLink(title: RankingCopy.title, subtitle: "Quién puso primero", systemImage: "bolt.fill")
                }
                .buttonStyle(.plain)
                NavigationLink(value: DetailRoute.reminders(porko.id)) {
                    rowLink(
                        title: "Recordatorios",
                        subtitle: porko.othersWhoOwe.isEmpty ? "Nadie está debiendo" : "Para quien todavía no puso",
                        systemImage: "bell.fill"
                    )
                }
                .buttonStyle(.plain)
                Button {
                    WhatsApp.open(WhatsAppCopy.invite(
                        title: porko.title,
                        share: Money.format(porko.shareAmount),
                        slug: porko.slug
                    ))
                } label: {
                    Text("Invitar por WhatsApp")
                }
                .buttonStyle(PorkoSecondaryButtonStyle())

                if porko.slug == "asado-fin-de-ano" {
                    demoCard
                }
            }
            .padding(20)
        }
        .porkoScreen()
    }

    private func header(_ porko: Porko) -> some View {
        VStack(spacing: 14) {
            Text(porko.emoji).font(.system(size: 42))
            Text(porko.title)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(PorkoColor.night)
                .multilineTextAlignment(.center)
            Text("Cierra el \(PorkoDates.pretty(porko.eventDate))")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(PorkoColor.inkSoft)

            ZStack {
                ProgressRing(progress: porko.progress)
                    .frame(width: 188, height: 188)
                VStack(spacing: 2) {
                    Text("\(Int((porko.progress * 100).rounded()))%")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(PorkoColor.night)
                    Text(Money.format(porko.collected))
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(PorkoColor.teal)
                    Text("de \(Money.format(porko.targetAmount))")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 6)

            Text("\(porko.paidCount) de \(porko.participants.count) pagaron · \(Money.format(porko.shareAmount)) cada uno")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PorkoColor.inkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var paidBanner: some View {
        Text(PayCopy.success)
            .font(.system(.body, design: .rounded).weight(.bold))
            .foregroundStyle(PorkoColor.teal)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(PorkoColor.green.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func participants(_ porko: Porko) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "La banda")
            VStack(spacing: 0) {
                ForEach(porko.participants) { person in
                    participantRow(person, porko: porko)
                    if person.id != porko.participants.last?.id {
                        Divider().overlay(PorkoColor.night.opacity(0.06))
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func participantRow(_ person: Participant, porko: Porko) -> some View {
        let name = vm.displayName(for: person)
        let paid = person.paidAt != nil
        return HStack(spacing: 12) {
            Text(String(name.prefix(1)).uppercased())
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(PorkoColor.night)
                .frame(width: 40, height: 40)
                .background(PorkoColor.tint(porko.tint).opacity(0.25))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(person.isCurrentUser ? "\(name) (vos)" : name)
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(PorkoColor.night)
                if let minutes = person.minutesToPay(since: porko.createdAt) {
                    Text("Pagó en \(RankingTime.short(minutes: minutes))")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)
                }
            }
            Spacer()
            Text(paid ? "Pagó" : "Falta")
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(paid ? PorkoColor.teal : PorkoColor.coral)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background((paid ? PorkoColor.green : PorkoColor.coral).opacity(0.16))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func rowLink(title: String, subtitle: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(PorkoColor.teal)
                .frame(width: 36, height: 36)
                .background(PorkoColor.green.opacity(0.18))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .foregroundStyle(PorkoColor.night)
                Text(subtitle)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(PorkoColor.inkSoft)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(PorkoColor.inkSoft)
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var demoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Notificaciones de pago")
            Text("Así se ve cuando un amigo paga. La push dice que faltan 3; el cartel de la app, en cuánto tardó.")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(PorkoColor.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Button("Simular que Juan pagó") {
                Task { await model.showFriendPaid(name: "Juan", minutes: 4, remaining: 3) }
            }
            .buttonStyle(PorkoPrimaryButtonStyle())
        }
        .padding(16)
        .background(PorkoColor.yellow.opacity(0.22))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
