import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        #if DEBUG
        if Showcase.isNeeded { Showcase() } else { tabs }
        #else
        tabs
        #endif
    }

    @ViewBuilder private var tabs: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            TimelineScreen()
                .miniPlayer()
                .tabItem { Label("Journey", systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
                .tag(AppTab.journey)
            AtlasScreen()
                .miniPlayer()
                .tabItem { Label("Atlas", systemImage: "map") }
                .tag(AppTab.atlas)
            ReaderScreen()
                .miniPlayer()
                .tabItem { Label("Read", systemImage: "book") }
                .tag(AppTab.read)
            LibraryScreen()
                .miniPlayer()
                .tabItem { Label("Listen", systemImage: "music.note") }
                .tag(AppTab.library)
            GalleryScreen()
                .miniPlayer()
                .tabItem { Label("Gallery", systemImage: "photo.on.rectangle.angled") }
                .tag(AppTab.gallery)
        }
        .sheet(isPresented: $model.wantsPaywall) { PaywallScreen() }
    }
}

struct WelcomeView: View {
    let begin: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        // Scrolls only when large text needs more room than the screen has.
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 14) {
                    Text(AppConfig.name).font(Theme.title(40)).multilineTextAlignment(.center)
                    Ornament(width: 190)
                    Text("See the story. Walk the land. Keep your place.")
                        .font(Theme.body).italic().multilineTextAlignment(.center)
                    Button("Begin", action: begin).buttonStyle(GoldButtonStyle())
                    Text("Independent study companion. Not affiliated with or endorsed by The Church of Jesus Christ of Latter-day Saints.")
                        .font(.caption2).multilineTextAlignment(.center).opacity(0.85)
                }
                .foregroundStyle(Theme.heading)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
                .padding(.top, 56)
                // The soft backing follows the text, so it stays readable at any size.
                .background {
                    LinearGradient(stops: [.init(color: .clear, location: 0),
                                           .init(color: Theme.background.opacity(0.94), location: 0.2),
                                           .init(color: Theme.background, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                        // Reach past the bottom edge so no painting shows under the text.
                        .padding(.bottom, -120)
                }
                .arrives(shown, delay: 0.35)
                .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .bottom)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            // The painting settles slowly into place once, then stays still.
            Painting(name: "dawn")
                .scaleEffect(shown || reduceMotion ? 1 : 1.12)
                .animation(.smooth(duration: 2.4), value: shown)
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
