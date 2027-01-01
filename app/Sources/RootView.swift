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
            LibraryScreen()
                .tabItem { Label("Listen", systemImage: "music.note") }
                .tag(AppTab.library)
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
        VStack(spacing: 14) {
            Spacer()
            Text(AppConfig.name).font(Theme.title(40))
            Ornament(width: 190)
            Text("See the story. Walk the land. Keep your place.")
                .font(Theme.body).italic().multilineTextAlignment(.center)
            Button("Begin", action: begin).buttonStyle(GoldButtonStyle())
            Text("Independent study companion. Not affiliated with or endorsed by The Church of Jesus Christ of Latter-day Saints.")
                .font(.caption2).multilineTextAlignment(.center).opacity(0.85)
        }
        .foregroundStyle(Theme.heading)
        .arrives(shown, delay: 0.35)
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            // The painting settles slowly into place once, then stays still.
            Painting(name: "dawn")
                .scaleEffect(shown || reduceMotion ? 1 : 1.12)
                .animation(.smooth(duration: 2.4), value: shown)
                .overlay {
                    LinearGradient(stops: [.init(color: .clear, location: 0.42),
                                           .init(color: Theme.background.opacity(0.92), location: 0.68),
                                           .init(color: Theme.background, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                }
                .ignoresSafeArea()
        }
        .onAppear { shown = true }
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
