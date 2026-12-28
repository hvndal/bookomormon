import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            TimelineScreen()
                .tabItem { Label("Journey", systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
                .tag(AppTab.journey)
            AtlasScreen()
                .tabItem { Label("Atlas", systemImage: "map") }
                .tag(AppTab.atlas)
            ReaderScreen()
                .tabItem { Label("Read", systemImage: "book") }
                .tag(AppTab.read)
            GalleryScreen()
                .tabItem { Label("Gallery", systemImage: "photo.on.rectangle.angled") }
                .tag(AppTab.gallery)
        }
    }
}

struct WelcomeView: View {
    let begin: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                column([("painting03", 180), ("painting09", 230)]).offset(y: drift(-22))
                column([("painting01", 250), ("painting06", 160)]).offset(y: drift(22))
            }
            // One slow drift as the page opens, then still.
            .animation(.smooth(duration: 1.6), value: shown)
            .padding(.horizontal, 8)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .clipped()
            Text(AppConfig.name).font(Theme.title(34)).foregroundStyle(Theme.heading)
            Text("See the story. Walk the land. Keep your place.")
                .font(Theme.body).italic().multilineTextAlignment(.center)
            Button("Begin", action: begin).buttonStyle(GoldButtonStyle())
            Text("Independent study companion. Not affiliated with or endorsed by The Church of Jesus Christ of Latter-day Saints.")
                .font(.caption2).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .foregroundStyle(Theme.text)
        .background(Theme.background.ignoresSafeArea())
        .onAppear { shown = true }
    }

    private func drift(_ distance: CGFloat) -> CGFloat {
        shown || reduceMotion ? 0 : distance
    }

    private func column(_ items: [(String, CGFloat)]) -> some View {
        VStack(spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Painting(name: item.0)
                    .frame(height: item.1)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .arrives(shown, delay: Double(index) * 0.18, travel: 28)
            }
        }
    }
}

/// An image that fills whatever frame it is given without stretching the layout.
struct Painting: View {
    let name: String
    var body: some View {
        Color.clear
            .overlay(Image(name).resizable().scaledToFill().allowsHitTesting(false))
            .clipped()
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }
}
