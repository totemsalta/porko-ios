import Observation
import SwiftUI
import UIKit

struct PayShareView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var vm: PayShareViewModel?
    var onFinished: () -> Void
    private let porkoID: UUID

    init(porkoID: UUID, onFinished: @escaping () -> Void) {
        self.porkoID = porkoID
        self.onFinished = onFinished
        _vm = State(initialValue: nil)
    }

    var body: some View {
        Group {
            if let vm {
                content(vm)
            } else {
                ProgressView().tint(PorkoColor.green)
            }
        }
        .navigationTitle(PayCopy.screenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(PorkoColor.cream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .porkoScreen()
        .task { await bootstrap() }
    }

    private func bootstrap() async {
        if vm == nil {
            vm = PayShareViewModel(
                porkoID: porkoID,
                payments: model.payments,
                repository: model.repository
            )
        }
        await vm?.load()
    }

    @ViewBuilder
    private func content(_ vm: PayShareViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let porko = vm.porko {
                    Text(porko.title)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(PorkoColor.night)
                    Text(Money.format(porko.shareAmount))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(PorkoColor.night)
                    Text("Tu parte. Mercado Pago, simulado.")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mercado Pago")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                        Text("En producción esto abre Checkout Pro con ASWebAuthenticationSession. Hoy se confirma en el celu y no se cobra nada.")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(PorkoColor.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    switch vm.phase {
                    case .review, .confirming:
                        Button {
                            Task { await vm.confirm() }
                        } label: {
                            if vm.phase == .confirming {
                                ProgressView().tint(PorkoColor.night)
                            } else {
                                Text(PayCopy.button)
                            }
                        }
                        .buttonStyle(PorkoPrimaryButtonStyle())
                        .disabled(vm.phase == .confirming || vm.me == nil || vm.me?.paidAt != nil)
                    case .success:
                        success
                    case .failed(let message):
                        Text(message)
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(PorkoColor.coral)
                        Button(PayCopy.button) {
                            Task { await vm.confirm() }
                        }
                        .buttonStyle(PorkoPrimaryButtonStyle())
                    }
                } else {
                    Text("No encontramos ese Porko.")
                        .foregroundStyle(PorkoColor.coral)
                }
            }
            .padding(20)
        }
        .onChange(of: vm.phase) { oldPhase, newPhase in
            if oldPhase == .confirming, newPhase == .success {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onFinished()
            }
        }
    }

    private var success: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(PorkoColor.green)
            Text(PayCopy.success)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(PorkoColor.night)
                .multilineTextAlignment(.center)
            Button("Volver al Porko") {
                onFinished()
                dismiss()
            }
            .buttonStyle(PorkoPrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }
}
