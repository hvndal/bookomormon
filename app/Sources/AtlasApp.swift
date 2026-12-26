import AtlasCore
import SwiftUI

@main
struct AtlasApp: App {
    @State private var model = AppModel()
    @State private var store = Store()
    @AppStorage("nightMode") private var nightMode = false
    @AppStorage("welcomed") private var welcomed = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            Group {
                if welcomed { RootView() } else { WelcomeView { welcomed = true } }
            }
            .environment(model)
            .environment(store)
            .tint(Theme.gold)
            .preferredColorScheme(nightMode ? .dark : .light)
            .task { await store.start() }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { model.recordOpen() }
        }
    }
}
