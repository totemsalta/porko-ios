import Observation
import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model
    @State private var path = NavigationPath()
    @State private var showCreate = false
    @State private var pendingOpen: UUID? = nil
    @State private var confirmReset = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Hola, \(model.firstName)")
                        .font(.system(.body, design: .rounded).weight(.medium))
                        .foregroundStyle(PorkoColor.inkSoft)

                    HStack(spacing: 12) {
                        SummaryChip(title: "Juntado", value: Money.format(model.homeVM.collected), tint: PorkoColor.green)
                        SummaryChip(title: "Te falta", value: Money.format(model.homeVM.missing), tint: PorkoColor.coral)
                    }

                    if model.homeVM.isLoading && model.homeVM.porkos.isEmpty {
                        ProgressView()
                            .tint(PorkoColor.green)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    } else if model.homeVM.porkos.isEmpty {
                        Text("Todavía no armaste ningún Porko. Invitá a la banda y arranquemos.")
                            .font(.system(.body, design: .rounded))
                            .foregroundStyle(PorkoColor.inkSoft)
                            .padding(.top, 24)
                    } else {
                        ForEach(model.homeVM.porkos) { porko in
                            NavigationLink(value: porko.id) {
                                PorkoSummaryCard(porko: porko)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 12)
            }
            .refreshable { await model.homeVM.load() }
            .background(PorkoColor.cream)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button {
                    showCreate = true
                } label: {
                    Text(HomeCopy.create)
                }
                .buttonStyle(PorkoPrimaryButtonStyle())
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(PorkoColor.cream)
            }
            .navigationTitle(HomeCopy.title)
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(PorkoColor.cream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            model.signOut()
                        } label: {
                            Label("Salir", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                        Button(role: .destructive) {
                            confirmReset = true
                        } label: {
                            Label("Borrar datos de prueba", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(PorkoColor.night)
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                DetailHost(porkoID: id)
            }
            .sheet(isPresented: $showCreate, onDismiss: openCreated) {
                CreatePorkoView { id in
                    pendingOpen = id
                }
            }
            .confirmationDialog(
                "¿Borramos los Porkos de prueba?",
                isPresented: $confirmReset,
                titleVisibility: .visible
            ) {
                Button("Borrar", role: .destructive) {
                    Task { await model.resetPorkos() }
                }
                Button("Cancelar", role: .cancel) {}
            }
        }
        .tint(PorkoColor.teal)
        .porkoScreen()
        .task { await model.homeVM.load() }
    }

    private func openCreated() {
        guard let id = pendingOpen else { return }
        pendingOpen = nil
        path.append(id)
    }
}
