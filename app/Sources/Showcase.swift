#if DEBUG
import SwiftUI

/// Screens that exist only so the build can photograph them for the store.
struct Showcase: View {
    var body: some View {
        switch Shot.name {
        case "widget":
            VStack(spacing: 24) {
                widget(small: false, width: 364)
                HStack(spacing: 24) {
                    widget(small: true, width: 170)
                    Spacer()
                }
                .frame(width: 364)
                Spacer()
            }
            .padding(.top, 72)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { Painting(name: "dawn").ignoresSafeArea() }
        case "paywall":
            PaywallScreen()
        default:
            NavigationStack { TipJarScreen() }
        }
    }

    private func widget(small: Bool, width: CGFloat) -> some View {
        VerseOfDayContent(entry: .forDay(.now), small: small)
            .padding(16)
            .frame(width: width, height: 170)
            .background { VerseOfDayBackground() }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    static var isNeeded: Bool { ["widget", "paywall", "tipjar"].contains(Shot.name) }
}
#endif
