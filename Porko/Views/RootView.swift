import Observation
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.gate {
            case .splash:
                SplashView()
            case .auth:
                AuthFlowView()
            case .confirm:
                ConfirmEmailView()
            case .home:
                HomeView()
            }
        }
        .environment(\.locale, Locale(identifier: "es_AR"))
        .overlay(alignment: .bottom) {
            if let notice = model.inAppNotice {
                InAppBanner(notice: notice)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onTapGesture { model.inAppNotice = nil }
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.86), value: model.inAppNotice)
        .task {
            await model.finishSplash()
        }
    }
}
