import AtlasCore
import SwiftUI

struct TimelineScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @State private var order: TimelineOrder = .book
    @State private var showSettings = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    Picker("Order", selection: $order.animation(reduceMotion ? nil : .spring(duration: 0.6))) {
                        Text("Book order").tag(TimelineOrder.book)
                        Text("As it happened").tag(TimelineOrder.happened)
                    }
                    .pickerStyle(.segmented)

                    if model.reminder.shouldShow(at: .now), let url = AppConfig.writeReviewURL {
                        reviewCard(url)
                    }

                    ForEach(Timeline.sorted(Timeline.events, by: order)) { event in
                        if Access.canOpen(book: event.book, unlocked: store.unlocked) {
                            NavigationLink(value: event) { row(event, locked: false) }
                        } else {
                            Button { showPaywall = true } label: { row(event, locked: true) }
                        }
                    }
                }
                .padding(16)
                .buttonStyle(.plain)
            }
            .background(Theme.background)
            .navigationTitle("Timeline")
            .toolbar {
                Button { showSettings = true } label: { Image(systemName: "gearshape") }
                    .accessibilityLabel("Settings")
            }
            .navigationDestination(for: TimelineEvent.self) { EventDetail(event: $0) }
            .sheet(isPresented: $showSettings) { SettingsScreen() }
            .sheet(isPresented: $showPaywall) { PaywallScreen() }
        }
    }

    private func row(_ event: TimelineEvent, locked: Bool) -> some View {
        let isFlashback = order == .book && event.flashbackNote != nil
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(isFlashback ? "\(event.yearLabel)   ↺ FLASHBACK" : event.yearLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isFlashback ? Theme.copper : Theme.gold)
                Spacer()
                if locked { Image(systemName: "lock").foregroundStyle(Theme.muted) }
            }
            Text(event.title).font(.system(.headline, design: .serif)).foregroundStyle(Theme.text)
            Text(event.chapterLabel).font(.caption).foregroundStyle(Theme.muted)
        }
        .cardStyle()
    }

    /// A quiet, dismissible card. It never pops up and never asks for a star rating.
    private func reviewCard(_ url: URL) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Enjoying your study?").font(.system(.headline, design: .serif))
            Text("A review on the App Store helps other families find this.")
                .font(.subheadline).foregroundStyle(Theme.muted)
            HStack {
                Button("Leave a review") {
                    model.markReviewPageOpened()
                    openURL(url)
                }
                .buttonStyle(.borderedProminent)
                Button("Not now") { model.dismissReviewCard() }.buttonStyle(.borderless)
            }
        }
        .cardStyle()
    }
}

struct EventDetail: View {
    let event: TimelineEvent
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(event.yearLabel).font(.caption.weight(.semibold)).foregroundStyle(Theme.copper)
                Text(event.title).font(Theme.title(28)).foregroundStyle(Theme.heading)
                if let note = event.flashbackNote {
                    Label("Why the jump", systemImage: "arrow.uturn.backward").font(.headline)
                    Text(note).font(Theme.body)
                }
                if let id = event.placeID, let place = Place.all.first(where: { $0.id == id }) {
                    Button { model.showPlace(id) } label: {
                        Label("\(place.name): see on the atlas", systemImage: "map").cardStyle()
                    }
                }
                Button("Read \(event.chapterLabel)") {
                    model.open(ChapterRef(book: event.book, chapter: event.chapter))
                }
                .buttonStyle(GoldButtonStyle())
            }
            .padding(24)
            .foregroundStyle(Theme.text)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}
