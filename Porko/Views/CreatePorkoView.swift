import Observation
import SwiftUI

struct CreatePorkoView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var vm = CreatePorkoViewModel()
    @FocusState private var focused: Field?

    var onCreated: (UUID) -> Void

    private enum Field: Hashable {
        case title, share, friends
    }

    var body: some View {
        @Bindable var vm = vm

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Motivo, meta, fecha y cuánto pone cada uno.")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)

                    HStack(spacing: 8) {
                        ForEach(CreatePorkoViewModel.occasions) { occasion in
                            Button {
                                vm.select(occasion)
                            } label: {
                                VStack(spacing: 4) {
                                    Text(occasion.emoji).font(.title2)
                                    Text(occasion.label)
                                        .font(.system(.caption, design: .rounded).weight(.semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(vm.emoji == occasion.emoji ? PorkoColor.tint(occasion.tint).opacity(0.28) : Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(PorkoColor.night)
                        }
                    }

                    labeled("Motivo") {
                        TextField("Asado de fin de año", text: $vm.title)
                            .focused($focused, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focused = .share }
                            .porkoField()
                    }

                    labeled("Aporte por persona") {
                        TextField("12500", text: $vm.shareText)
                            .keyboardType(.numberPad)
                            .focused($focused, equals: .share)
                            .onChange(of: vm.shareText) { _, newValue in
                                vm.shareText = String(newValue.filter(\.isNumber).prefix(8))
                            }
                            .porkoField()
                    }

                    labeled("¿Con quién? Separá los nombres con coma") {
                        TextField("Juan, Meli, Tomi", text: $vm.friendsText)
                            .textInputAutocapitalization(.words)
                            .focused($focused, equals: .friends)
                            .porkoField()
                    }

                    DatePicker(
                        "Fecha",
                        selection: $vm.eventDate,
                        displayedComponents: .date
                    )
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(PorkoColor.night)
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Meta")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        Text(Money.format(vm.targetAmount))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(PorkoColor.night)
                        Text("Van a ser \(vm.peopleCount) \(vm.peopleCount == 1 ? "persona" : "personas"), vos incluido.")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(PorkoColor.inkSoft)
                    }

                    if let error = vm.error {
                        Text(error)
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(PorkoColor.coral)
                    }

                    Button {
                        focused = nil
                        Task { await create() }
                    } label: {
                        if vm.isBusy {
                            ProgressView().tint(PorkoColor.night)
                        } else {
                            Text("Crear Porko")
                        }
                    }
                    .buttonStyle(PorkoPrimaryButtonStyle())
                    .disabled(vm.isBusy)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Nuevo Porko")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(PorkoColor.cream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { focused = nil }
                }
            }
        }
        .tint(PorkoColor.teal)
        .porkoScreen()
    }

    private func labeled<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PorkoColor.night)
            content()
        }
    }

    private func create() async {
        guard let id = await vm.submit(creatorName: model.yourName, repository: model.repository) else { return }
        await model.homeVM.load()
        onCreated(id)
        dismiss()
    }
}
