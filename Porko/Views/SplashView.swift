import SwiftUI

struct SplashView: View {
    @State private var shown = false

    var body: some View {
        ZStack {
            PorkoColor.night.ignoresSafeArea()
            RadialGradient(
                colors: [PorkoColor.teal.opacity(0.95), PorkoColor.night],
                center: .center,
                startRadius: 10,
                endRadius: 480
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                LogoMark(diameter: 210)
                    .scaleEffect(shown ? 1 : 0.86)
                    .opacity(shown ? 1 : 0)
                Text("porko")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .tracking(-1.4)
                    .opacity(shown ? 1 : 0)
                Text("Juntá la plata con amigos, sin quedar mal.")
                    .font(.system(.body, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(shown ? 1 : 0)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.78)) {
                shown = true
            }
        }
    }
}
