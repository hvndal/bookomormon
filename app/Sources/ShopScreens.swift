import AtlasCore
import SwiftUI

struct PaywallScreen: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var done = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HeroPainting(name: "plates", height: 240)
                Text("Unlock the whole record").font(Theme.title(26)).foregroundStyle(Theme.heading)
                VStack(alignment: .leading, spacing: 10) {
                    Label("Timeline from Jarom to Moroni, plus Ether", systemImage: "checkmark.circle.fill")
                    Label("Every place on the atlas", systemImage: "checkmark.circle.fill")
                }
                Text("Pay once. No subscription. Reading and search stay free.")
                    .font(.footnote).foregroundStyle(Theme.muted)
                Button {
                    Task { await store.buy(ProductID.unlock) }
                } label: {
                    // The button carries the whole story: label, spinner, tick.
                    if done {
                        Image(systemName: "checkmark").font(.title2.bold())
                    } else if store.purchasing == ProductID.unlock {
                        ProgressView().tint(Theme.onGold)
                    } else {
                        Text(store.price(ProductID.unlock).map { String(localized: "Unlock for \($0)") } ?? String(localized: "Unlock"))
                    }
                }
                .buttonStyle(GoldButtonStyle())
                .disabled(store.purchasing != nil || done)
                .padding(.horizontal, 24)
                Button("Restore purchase") { Task { await store.restore() } }
                Button("Not now") { dismiss() }.foregroundStyle(Theme.muted)
            }
            .foregroundStyle(Theme.text)
            .padding(.bottom, 24)
        }
        .background(Theme.background)
        .sensoryFeedback(.success, trigger: store.successCount)
        .task { await store.loadProducts() }
        .onChange(of: store.unlocked) { _, unlocked in
            guard unlocked else { return }
            withAnimation(Motion.medium) { done = true }
            Task {
                try? await Task.sleep(for: .seconds(1))
                dismiss()
            }
        }
        .storeMessage(store)
    }
}

struct TipJarScreen: View {
    @Environment(Store.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var quantity = 1

    var body: some View {
        List {
            Section {
                Text("One person builds this. Tips keep it growing.").font(Theme.body)
            }
            Section("Casseroles") {
                Stepper(value: $quantity.animation(Motion.small), in: 1...10) {
                    Text("\(quantity) × \(store.price(ProductID.casserole) ?? "—")")
                        .contentTransition(.numericText(value: Double(quantity)))
                }
                Button {
                    Task { await store.buy(ProductID.casserole, quantity: quantity) }
                } label: {
                    HStack {
                        Group {
                            if quantity == 1 { Text("Give a casserole") } else { Text("Give \(quantity) casseroles") }
                        }
                        .contentTransition(.numericText(value: Double(quantity)))
                        Spacer()
                        if store.purchasing == ProductID.casserole { ProgressView() }
                    }
                }
                .disabled(store.purchasing != nil)
                .sensoryFeedback(.selection, trigger: quantity)
            }
            Section("Supporters") {
                // Perks are only promised when there is a working way to deliver them.
                tier(ProductID.ward, "Feed the whole ward",
                     AppConfig.supportEmail.isEmpty ? "Includes the full unlock, with our thanks"
                     : "Full unlock, and your suggestions by email")
                tier(ProductID.stake, "Feed the whole stake",
                     AppConfig.supportEmail.isEmpty ? "Includes the full unlock, with our deepest thanks"
                     : "Full unlock, suggestions by email, and a reply from the builder")
            }
            if store.isSupporter, let url = suggestionURL {
                Section { Button("Email a suggestion") { openURL(url) } }
            }
            Section {
                Button("Restore purchases") { Task { await store.restore() } }
                Text("Paid through the App Store. Not a charitable donation or tithing.")
                    .font(.caption).foregroundStyle(Theme.muted)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Bring a casserole")
        .overlay(alignment: .bottom) { PlateBurst(trigger: store.successCount) }
        .sensoryFeedback(.success, trigger: store.successCount)
        .onChange(of: store.successCount) { store.message = String(localized: "Thank you. That means a lot.") }
        .task { await store.loadProducts() }
    }

    private var suggestionURL: URL? {
        AppConfig.supportEmail.isEmpty ? nil : URL(string: "mailto:\(AppConfig.supportEmail)?subject=Suggestion")
    }

    private func tier(_ id: String, _ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
        Button {
            Task { await store.buy(id) }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title).font(.system(.headline, design: .serif))
                    Spacer()
                    if store.owned.contains(id) { Text("Yours") } else { Text(store.price(id) ?? "—") }
                }
                Text(detail).font(.caption).foregroundStyle(Theme.muted)
            }
        }
        .disabled(store.owned.contains(id))
    }
}

struct SettingsScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @AppStorage("nightMode") private var nightMode = false
    @AppStorage("textSize") private var textSize = 20.0

    var body: some View {
        NavigationStack {
            Form {
                Section("Reading") {
                    Toggle("Night mode", isOn: $nightMode)
                    VStack(alignment: .leading) {
                        Text("Text size")
                        Slider(value: $textSize, in: 16...30, step: 1)
                    }
                }
                Section("Support") {
                    NavigationLink("Bring a casserole") { TipJarScreen() }
                    if let url = AppConfig.writeReviewURL {
                        Button("Leave a review") {
                            model.markReviewPageOpened()
                            openURL(url)
                        }
                    }
                    Button("Restore purchases") { Task { await store.restore() } }
                }
                Section("About") {
                    Link("Open Gospel Library", destination: URL(string: "https://www.churchofjesuschrist.org/study/scriptures/bofm?lang=\(GospelLibrary.language(for: Bundle.main.preferredLocalizations.first ?? "en"))")!)
                    Text("\(AppConfig.name) is an independent study companion. It is not affiliated with, sponsored by or endorsed by The Church of Jesus Christ of Latter-day Saints.")
                        .font(.footnote).foregroundStyle(Theme.muted)
                    Text("Classic paintings: public domain, The Metropolitan Museum of Art. Other art was made for this app with AI.")
                        .font(.footnote).foregroundStyle(Theme.muted)
                    Text("Narration: LibriVox volunteers, public domain, hosted by the Internet Archive.")
                        .font(.footnote).foregroundStyle(Theme.muted)
                }
            }
            .navigationTitle("Settings")
            .toolbar { Button("Done") { dismiss() } }
            .storeMessage(store)
        }
    }
}

extension View {
    func storeMessage(_ store: Store) -> some View {
        alert(store.message ?? "", isPresented: Binding(
            get: { store.message != nil },
            set: { if !$0 { store.message = nil } }
        )) {
            Button("OK", role: .cancel) {}
        }
    }
}
