import SwiftUI
import UIKit

enum Theme {
    static let amber = Color(uiColor: rgb(0xFF9F45))
    static let ember = Color(uiColor: rgb(0xEB4B3D))

    static let card = adaptive(light: 0xFFFFFF, dark: 0x2A1F1D)
    static let ink = adaptive(light: 0x2E1C18, dark: 0xFFF3EC)
    static let inkSoft = adaptive(light: 0x80645C, dark: 0xC2A79D)
    static let track = adaptive(light: 0xF3E4DB, dark: 0x40302C)

    static let accentGradient = LinearGradient(
        colors: [amber, ember],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let background = LinearGradient(
        colors: [
            adaptive(light: 0xFFEBDA, dark: 0x2B1814),
            adaptive(light: 0xFFF8F3, dark: 0x140E0D)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let habitColors: [Color] = [
        Color(uiColor: rgb(0xEB4B3D)),
        Color(uiColor: rgb(0xE8842A)),
        Color(uiColor: rgb(0x3E9B6E)),
        Color(uiColor: rgb(0x2F8FB3)),
        Color(uiColor: rgb(0x7A68D0)),
        Color(uiColor: rgb(0xCF5387))
    ]

    static let habitColorNames: [String] = ["Red", "Orange", "Green", "Blue", "Purple", "Pink"]

    static let habitSymbols: [String] = [
        "figure.run", "book.fill", "drop.fill", "bed.double.fill",
        "dumbbell.fill", "leaf.fill", "brain.head.profile", "pencil",
        "music.note", "fork.knife", "heart.fill", "sun.max.fill"
    ]

    static func habitColor(_ index: Int) -> Color {
        habitColors[index % habitColors.count]
    }

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        let lightColor: UIColor = rgb(light)
        let darkColor: UIColor = rgb(dark)
        return Color(uiColor: UIColor { (traits: UITraitCollection) -> UIColor in
            traits.userInterfaceStyle == .dark ? darkColor : lightColor
        })
    }

    private static func rgb(_ hex: UInt32) -> UIColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        return UIColor(red: red, green: green, blue: blue, alpha: 1)
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 28)
            .frame(minHeight: 54)
            .background(Theme.accentGradient, in: Capsule())
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.25), value: configuration.isPressed)
    }
}
