import SwiftUI

struct LogoMark: View {
    var diameter: CGFloat = 220

    private let colors: [Color] = [
        Color(hex: 0xFF6F59),
        Color(hex: 0xFFC736),
        Color(hex: 0x12C98A),
        Color(hex: 0x2EC4B6),
        Color(hex: 0xFFB4C8)
    ]

    var body: some View {
        ZStack {
            ForEach(0..<colors.count, id: \.self) { index in
                bubble(colors[index])
                    .rotationEffect(.degrees(Double(index) * 72))
            }
            PiggyFace()
                .frame(width: diameter * 0.38, height: diameter * 0.38)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityLabel("Porko")
    }

    private func bubble(_ color: Color) -> some View {
        let size = diameter * 0.34
        return ZStack {
            Circle().fill(color)
            Circle()
                .fill(color)
                .frame(width: size * 0.4, height: size * 0.4)
                .offset(y: size * 0.46)
            Circle()
                .fill(Color.white.opacity(0.28))
                .frame(width: size * 0.28, height: size * 0.18)
                .offset(x: -size * 0.1, y: -size * 0.12)
        }
        .frame(width: size, height: size)
        .offset(y: -diameter * 0.27)
    }
}

struct PiggyFace: View {
    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let unit = side / 100
            ZStack {
                Circle()
                    .fill(Color(hex: 0xFFB6AA))
                    .frame(width: 32 * unit, height: 32 * unit)
                    .offset(x: -24 * unit, y: -28 * unit)
                Circle()
                    .fill(Color(hex: 0xFFB6AA))
                    .frame(width: 32 * unit, height: 32 * unit)
                    .offset(x: 24 * unit, y: -28 * unit)
                Ellipse()
                    .fill(Color(hex: 0xFFF9EE))
                    .frame(width: 86 * unit, height: 74 * unit)
                    .offset(y: 4 * unit)
                Capsule()
                    .fill(PorkoColor.night)
                    .frame(width: 20 * unit, height: 3.5 * unit)
                    .offset(y: -16 * unit)
                Circle()
                    .fill(PorkoColor.yellow)
                    .frame(width: 16 * unit, height: 16 * unit)
                    .offset(x: 18 * unit, y: -22 * unit)
                Circle()
                    .stroke(PorkoColor.night.opacity(0.35), lineWidth: max(1, unit))
                    .frame(width: 8 * unit, height: 8 * unit)
                    .offset(x: 18 * unit, y: -22 * unit)
                Circle()
                    .fill(PorkoColor.night)
                    .frame(width: 6.5 * unit, height: 6.5 * unit)
                    .offset(x: -12 * unit, y: -2 * unit)
                Circle()
                    .fill(PorkoColor.night)
                    .frame(width: 6.5 * unit, height: 6.5 * unit)
                    .offset(x: 12 * unit, y: -2 * unit)
                Capsule()
                    .fill(Color(hex: 0xFF8E86))
                    .frame(width: 30 * unit, height: 18 * unit)
                    .offset(y: 14 * unit)
                Circle()
                    .fill(PorkoColor.night.opacity(0.75))
                    .frame(width: 3.5 * unit, height: 3.5 * unit)
                    .offset(x: -5 * unit, y: 14 * unit)
                Circle()
                    .fill(PorkoColor.night.opacity(0.75))
                    .frame(width: 3.5 * unit, height: 3.5 * unit)
                    .offset(x: 5 * unit, y: 14 * unit)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}
