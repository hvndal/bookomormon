import SwiftUI

/// The gold flourish that separates sections.
struct Ornament: View {
    var width: CGFloat = 220
    var body: some View {
        Image("ornament")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .foregroundStyle(Theme.gold)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}

/// A painting at the top of a page. It moves a little slower than the page and
/// stretches when pulled, and fades softly into the background.
struct HeroPainting: View {
    let name: String
    var height: CGFloat = 220
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Painting(name: name)
            .frame(height: height)
            .visualEffect { [reduceMotion, height] content, proxy in
                let y = reduceMotion ? 0 : proxy.frame(in: .scrollView).minY
                return content
                    .scaleEffect(y > 0 ? 1 + y / height : 1, anchor: .bottom)
                    .offset(y: y < 0 ? -y * 0.35 : 0)
            }
            // Clip the bottom only, so a pull can still stretch the painting upward.
            .mask { Rectangle().padding(.top, -1000) }
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, Theme.background], startPoint: .top, endPoint: .bottom)
                    .frame(height: height * 0.4)
            }
    }
}

extension View {
    /// Cards fade and settle as they scroll into view.
    func softScroll() -> some View {
        modifier(SoftScroll())
    }
}

private struct SoftScroll: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let still = reduceMotion
        return content.scrollTransition(.animated(Motion.medium)) { view, phase in
            view
                .opacity(phase.isIdentity ? 1 : 0.55)
                .scaleEffect(still || phase.isIdentity ? 1 : 0.96)
        }
    }
}

/// A pointed window arch, used to frame art like a church window.
struct Arch: Shape {
    func path(in rect: CGRect) -> Path {
        let spring = rect.minY + min(rect.width * 0.55, rect.height * 0.5)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: spring))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                          control: CGPoint(x: rect.minX, y: rect.minY + rect.width * 0.08))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: spring),
                          control: CGPoint(x: rect.maxX, y: rect.minY + rect.width * 0.08))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
