import SwiftUI
import UIKit

private func dynamic(_ day: UInt32, _ night: UInt32) -> Color {
    func ui(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
    return Color(UIColor { $0.userInterfaceStyle == .dark ? ui(night) : ui(day) })
}

enum Theme {
    static let background = dynamic(0xFBF8F1, 0x0E1424)
    static let surface = dynamic(0xFFFFFF, 0x161E33)
    static let raised = dynamic(0xEFE8D8, 0x222C46)
    static let gold = dynamic(0x8A6420, 0xD4A94E)
    static let onGold = dynamic(0xFFFDF8, 0x2A2116)
    static let heading = dynamic(0x4A3A17, 0xEBCF8A)
    static let text = dynamic(0x2B2418, 0xF3E9D2)
    static let muted = dynamic(0x6C6556, 0x9AA3BA)
    static let copper = dynamic(0x9A4F25, 0xB8693D)
    static let river = dynamic(0x2F6F82, 0x4C93A8)

    static func title(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .serif) }
    static let body = Font.system(.title3, design: .serif)
}

/// One set of motion values for the whole app: calm, unhurried, no bounce on screens.
enum Motion {
    static let press = Animation.easeOut(duration: 0.12)
    static let small = Animation.easeOut(duration: 0.18)
    static let medium = Animation.smooth(duration: 0.32)
    static let large = Animation.smooth(duration: 0.55)
    /// The journey drawing itself: rail, river and route.
    static let trace = Animation.easeInOut(duration: 1.1)
}

/// Shrinks slightly under the finger. With Reduce Motion it only dims.
struct Pressed: ViewModifier {
    let isPressed: Bool
    var scale = 0.96
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed && !reduceMotion ? scale : 1)
            .opacity(isPressed ? 0.85 : 1)
            .animation(Motion.press, value: isPressed)
    }
}

/// For large cards and pictures.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(Pressed(isPressed: configuration.isPressed, scale: 0.98))
    }
}

struct GoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.onGold)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Theme.gold, in: Capsule())
            .modifier(Pressed(isPressed: configuration.isPressed))
    }
}

extension View {
    func cardStyle() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.gold.opacity(0.35)))
    }
}
