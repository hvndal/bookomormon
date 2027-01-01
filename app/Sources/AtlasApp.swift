import AtlasCore
import SwiftUI
import UIKit

@main
struct AtlasApp: App {
    @State private var model = AppModel()
    @State private var store = Store()
    @State private var narration = NarrationPlayer()
    @AppStorage("nightMode") private var nightMode = false
    @AppStorage("welcomed") private var welcomed = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init() {
        func serif(_ style: UIFont.TextStyle) -> UIFont {
            let base = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style)
            let descriptor = base.withDesign(.serif)?.withSymbolicTraits(.traitBold) ?? base
            return UIFont(descriptor: descriptor, size: 0)
        }
        let heading = UIColor(Theme.heading)
        UINavigationBar.appearance().largeTitleTextAttributes = [.font: serif(.largeTitle), .foregroundColor: heading]
        UINavigationBar.appearance().titleTextAttributes = [.font: serif(.headline), .foregroundColor: heading]
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if welcomed {
                    RootView().transition(.opacity)
                } else {
                    WelcomeView { withAnimation(Motion.large) { welcomed = true } }
                        .transition(.asymmetric(insertion: .identity, removal: reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 1.04))))
                        .zIndex(1)
                }
            }
            .environment(model)
            .environment(store)
            .environment(narration)
            .tint(Theme.gold)
            .preferredColorScheme(nightMode ? .dark : .light)
            .task { await store.start() }
            .onOpenURL { url in
                // Check purchases first, so a buyer opening a link is not shown the paywall.
                Task {
                    await store.refreshOwned()
                    model.follow(url, unlocked: store.unlocked)
                }
            }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { model.recordOpen() }
        }
    }
}
