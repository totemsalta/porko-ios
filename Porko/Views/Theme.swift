import SwiftUI

enum PorkoColor {
    static let green = Color(hex: 0x12C98A)
    static let teal = Color(hex: 0x0B6E69)
    static let yellow = Color(hex: 0xFFC736)
    static let coral = Color(hex: 0xFF6F59)
    static let night = Color(hex: 0x0F2524)
    static let cream = Color(hex: 0xFFF9EE)
    static let inkSoft = Color(hex: 0x0F2524).opacity(0.62)

    static func tint(_ name: String) -> Color {
        switch name {
        case "coral": return coral
        case "yellow": return yellow
        case "teal": return teal
        default: return green
        }
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

struct PorkoPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded).weight(.bold))
            .foregroundStyle(PorkoColor.night)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 24)
            .padding(.vertical, 16)
            .background(PorkoColor.green)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

struct PorkoSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded).weight(.semibold))
            .foregroundStyle(PorkoColor.teal)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 24)
            .padding(.vertical, 16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(PorkoColor.teal.opacity(0.35), lineWidth: 1.5)
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct PorkoFieldChrome: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(.body, design: .rounded))
            .foregroundStyle(PorkoColor.night)
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

extension View {
    func porkoField() -> some View {
        modifier(PorkoFieldChrome())
    }

    func porkoScreen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PorkoColor.cream.ignoresSafeArea())
    }
}
