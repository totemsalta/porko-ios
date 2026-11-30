import Observation
import SwiftUI

struct AuthFlowView: View {
    @Environment(AppModel.self) private var model
    @State private var vm = AuthViewModel()
    @FocusState private var focused: Field?

    private enum Field: Hashable {
        case name, email, password
    }

    var body: some View {
        @Bindable var vm = vm

        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                LogoMark(diameter: 92)
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 8) {
                    Text(vm.mode == .signUp ? AuthCopy.signUpTitle : AuthCopy.loginTitle)
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        .foregroundStyle(PorkoColor.night)
                    Text(vm.mode == .signUp
                         ? AuthCopy.signUpSubtitle
                         : "La cuenta queda en este iPhone. El mail no se manda de verdad.")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: 14) {
                    if vm.mode == .signUp {
                        field(AuthCopy.nameField) {
                            TextField("", text: $vm.name)
                                .textContentType(.name)
                                .textInputAutocapitalization(.words)
                                .focused($focused, equals: .name)
                                .submitLabel(.next)
                                .onSubmit { focused = .email }
                        }
                    }

                    field(AuthCopy.emailField) {
                        TextField("", text: $vm.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($focused, equals: .email)
                            .submitLabel(.next)
                            .onSubmit { focused = .password }
                    }

                    field(vm.mode == .signUp ? AuthCopy.passwordField : AuthCopy.loginPassword) {
                        SecureField("", text: $vm.password)
                            .textContentType(vm.mode == .signUp ? .newPassword : .password)
                            .focused($focused, equals: .password)
                            .submitLabel(.go)
                            .onSubmit { Task { await vm.submit(model: model) } }
                    }
                }

                if let error = vm.error {
                    Text(error)
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PorkoColor.coral)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    focused = nil
                    Task { await vm.submit(model: model) }
                } label: {
                    if vm.isBusy {
                        ProgressView().tint(PorkoColor.night)
                    } else {
                        Text(vm.mode == .signUp ? AuthCopy.signUpButton : AuthCopy.loginButton)
                    }
                }
                .buttonStyle(PorkoPrimaryButtonStyle())
                .disabled(vm.isBusy)

                Button(vm.mode == .signUp ? AuthCopy.goToLogin : AuthCopy.goToSignUp) {
                    vm.toggleMode()
                }
                .font(.system(.body, design: .rounded).weight(.semibold))
                .foregroundStyle(PorkoColor.teal)
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 22)
            .padding(.top, 28)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .porkoScreen()
    }

    private func field<Control: View>(_ title: String, @ViewBuilder control: () -> Control) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PorkoColor.night)
            control()
                .porkoField()
        }
    }
}

struct ConfirmEmailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            ZStack {
                Circle().fill(PorkoColor.green.opacity(0.2)).frame(width: 108, height: 108)
                Image(systemName: "envelope.open.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(PorkoColor.teal)
            }
            Text(AuthCopy.confirm)
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(PorkoColor.night)
                .multilineTextAlignment(.center)
            Text("En esta prueba el mail no sale. Este botón hace de link.")
                .font(.system(.body, design: .rounded))
                .foregroundStyle(PorkoColor.inkSoft)
                .multilineTextAlignment(.center)
            Spacer()
            Button("Ya confirmé") {
                try? model.confirmEmail()
            }
            .buttonStyle(PorkoPrimaryButtonStyle())
            Button("Usar otro mail") {
                model.signOut()
            }
            .font(.system(.body, design: .rounded).weight(.semibold))
            .foregroundStyle(PorkoColor.teal)
        }
        .padding(24)
        .porkoScreen()
    }
}
