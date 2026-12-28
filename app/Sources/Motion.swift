import SwiftUI

extension View {
    /// A one-time rise as content first arrives. Only a fade with Reduce Motion.
    func arrives(_ shown: Bool, delay: Double = 0, travel: CGFloat = 18) -> some View {
        modifier(Arrival(shown: shown, delay: delay, travel: travel))
    }

    /// On iOS 18 and later the tapped card grows into its page.
    @ViewBuilder func zoomSource(_ id: some Hashable, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder func zoomDestination(_ id: some Hashable, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            navigationTransition(.zoom(sourceID: id, in: namespace))
        } else {
            self
        }
    }
}

private struct Arrival: ViewModifier {
    let shown: Bool
    let delay: Double
    let travel: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : travel)
            .animation(Motion.large.delay(reduceMotion ? 0 : delay), value: shown)
    }
}

/// The one flourish: small gold plates rise and fade after a purchase is confirmed.
struct PlateBurst: View {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Frame {
        var rise = 0.0
        var opacity = 0.0
    }

    var body: some View {
        if !reduceMotion {
            Color.clear
                .frame(height: 1)
                .keyframeAnimator(initialValue: Frame(), trigger: trigger) { content, frame in
                    content.overlay(alignment: .bottom) { plates(frame) }
                } keyframes: { _ in
                    KeyframeTrack(\.rise) {
                        CubicKeyframe(1, duration: 1.3)
                    }
                    KeyframeTrack(\.opacity) {
                        LinearKeyframe(1, duration: 0.15)
                        LinearKeyframe(1, duration: 0.55)
                        LinearKeyframe(0, duration: 0.6)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func plates(_ frame: Frame) -> some View {
        ZStack {
            ForEach(0..<14, id: \.self) { i in
                RoundedRectangle(cornerRadius: 3)
                    .fill(Theme.gold)
                    .frame(width: 14, height: 18)
                    .rotationEffect(.degrees(frame.rise * (Double(i * 47 % 90) - 45)))
                    .offset(x: CGFloat((i * 61) % 280) - 140,
                            y: 60 - CGFloat(frame.rise) * CGFloat(240 + (i * 53) % 220))
            }
        }
        .opacity(frame.opacity)
    }
}

#if DEBUG
/// Launch arguments used only by the build's screenshot step. Not in release builds.
enum Shot {
    static var name: String { UserDefaults.standard.string(forKey: "shot") ?? "" }
    static var unlockAll: Bool { UserDefaults.standard.bool(forKey: "unlockAll") }
}
#else
enum Shot {
    static let name = ""
    static let unlockAll = false
}
#endif
