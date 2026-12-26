import AtlasCore
import SwiftUI

struct PaywallScreen: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Painting(name: "sea").frame(height: 220)
                Text("Unlock the whole record").font(Theme.title(26)).foregroundStyle(Theme.heading)
                VStack(alignment: .leading, spacing: 10) {
                    Label("Timeline from Jarom to Moroni, plus Ether", systemImage: "checkmark.circle.fill")
                    Label("Every place on the atlas", systemImage: "checkmark.circle.fill")
                }
                Text("Pay once. No subscription. Reading and search stay free.")
                    .font(.footnote).foregroundStyle(Theme.muted)
                Button(store.price(ProductID.unlock).map { "Unlock for \($0)" } ?? "Unlock") {
                    Task { await store.buy(ProductID.unlock) }
                }
                .buttonStyle(GoldButtonStyle())
                .padding(.horizontal, 24)
                Button("Restore purchase") { Task { await store.restore() } }
                Button("Not now") { dismiss() }.foregroundStyle(Theme.muted)
            }
            .foregroundStyle(Theme.text)
            .padding(.bottom, 24)
        }
        .background(Theme.background)
        .onChange(of: store.unlocked) { _, unlocked in if unlocked { dismiss() } }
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
                Stepper("\(quantity) × \(store.price(ProductID.casserole) ?? "—")", value: $quantity, in: 1...10)
                Button("Give \(quantity == 1 ? "a casserole" : "\(quantity) casseroles")") {
                    Task { await store.buy(ProductID.casserole, quantity: quantity) }
                }
            }
            Section("Supporters") {
                tier(ProductID.ward, "Feed the whole ward",
                     "Full unlock, update letters, early peeks, suggestions")
                tier(ProductID.stake, "Feed the whole stake",
                     "All of that, a say in what comes next, and a reply from the builder")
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
        .storeMessage(store)
    }

    private var suggestionURL: URL? {
        AppConfig.supportEmail.isEmpty ? nil : URL(string: "mailto:\(AppConfig.supportEmail)?subject=Suggestion")
    }

    private func tier(_ id: String, _ title: String, _ detail: String) -> some View {
        Button {
            Task { await store.buy(id) }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title).font(.system(.headline, design: .serif))
                    Spacer()
                    Text(store.owned.contains(id) ? "Yours" : store.price(id) ?? "—")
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
                    Link("Open Gospel Library", destination: URL(string: "https://www.churchofjesuschrist.org/study/scriptures/bofm?lang=eng")!)
                    Text("\(AppConfig.name) is an independent study companion. It is not affiliated with, sponsored by or endorsed by The Church of Jesus Christ of Latter-day Saints.")
                        .font(.footnote).foregroundStyle(Theme.muted)
                    Text("Paintings: public domain, The Metropolitan Museum of Art Open Access.")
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
