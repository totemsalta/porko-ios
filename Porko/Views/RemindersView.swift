import Observation
import SwiftUI
import UIKit

struct RemindersScreen: View {
    @Environment(AppModel.self) private var model
    let porkoID: UUID
    @State private var porko: Porko? = nil
    @State private var missing = false
    @State private var scheduling = false
    @State private var status: String? = nil
    @State private var copiedID: UUID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Si no pagan, el aviso sube de tono.")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(PorkoColor.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)

                if let porko {
                    ForEach(1...3, id: \.self) { level in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(level)")
                                .font(.system(.headline, design: .rounded).weight(.bold))
                                .foregroundStyle(PorkoColor.night)
                                .frame(width: 32, height: 32)
                                .background(level == 3 ? PorkoColor.coral.opacity(0.3) : PorkoColor.yellow.opacity(0.45))
                                .clipShape(Circle())
                            Text(ReminderCopy.message(level: level, amountARS: porko.shareAmount))
                                .font(.system(.body, design: .rounded).weight(.semibold))
                                .foregroundStyle(PorkoColor.night)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    Text("Probar ahora los manda a los 10, 25 y 45 segundos. En serio: a las 24 h, a los 3 días y el día que cierra, a las 10.")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        Task { await schedule(porko, demo: true) }
                    } label: {
                        if scheduling {
                            ProgressView().tint(PorkoColor.night)
                        } else {
                            Text("Probar ahora (en segundos)")
                        }
                    }
                    .buttonStyle(PorkoPrimaryButtonStyle())
                    .disabled(scheduling)

                    Button("Programar de verdad") {
                        Task { await schedule(porko, demo: false) }
                    }
                    .buttonStyle(PorkoSecondaryButtonStyle())
                    .disabled(scheduling)

                    if let status {
                        Text(status)
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(PorkoColor.teal)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if porko.othersWhoOwe.isEmpty {
                        Text("Nadie está debiendo. El chanchito está lleno.")
                            .font(.system(.body, design: .rounded).weight(.semibold))
                            .foregroundStyle(PorkoColor.teal)
                    } else {
                        SectionLabel(text: "Todavía no pusieron")
                        ForEach(porko.othersWhoOwe) { person in
                            debtor(person, porko: porko)
                        }
                    }
                } else if missing {
                    Text("No encontramos ese Porko.")
                        .foregroundStyle(PorkoColor.coral)
                } else {
                    ProgressView().tint(PorkoColor.green)
                }
            }
            .padding(20)
        }
        .navigationTitle("Recordatorios")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(PorkoColor.cream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .porkoScreen()
        .task { await load() }
    }

    private func debtor(_ person: Participant, porko: Porko) -> some View {
        let message = WhatsAppCopy.reminder(slug: porko.slug)
        return VStack(alignment: .leading, spacing: 8) {
            Text(person.name)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(PorkoColor.night)
            Text(message)
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(PorkoColor.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Button(ReminderCopy.whatsAppButton) {
                WhatsApp.open(message)
            }
            .buttonStyle(PorkoPrimaryButtonStyle())
            Button(copiedID == person.id ? "Mensaje copiado" : "Copiar mensaje") {
                UIPasteboard.general.string = message
                copiedID = person.id
            }
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(PorkoColor.teal)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func load() async {
        porko = await model.repository.detail(id: porkoID)
        missing = porko == nil
    }

    private func schedule(_ porko: Porko, demo: Bool) async {
        scheduling = true
        defer { scheduling = false }
        let ok = await model.scheduleReminders(for: porko, demo: demo)
        if ok {
            status = demo
                ? "Listo. Van a sonar en segundos, aunque salgas de Porko."
                : "Quedaron para dentro de 24 h, 3 días y el día del cierre."
        } else {
            status = "Activá los avisos de Porko en Ajustes para programarlos. El mensaje de WhatsApp anda igual."
        }
    }
}
