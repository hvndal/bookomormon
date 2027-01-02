import AtlasCore
import SwiftUI

struct TimelineScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @Namespace private var zoom
    @State private var showSettings = false
    @State private var showPaywall = false

    private var order: TimelineOrder { model.timelineOrder }

    var body: some View {
        @Bindable var model = model
        NavigationStack(path: $model.timelinePath) {
            ScrollView {
                HeroPainting(name: "tree", height: 190)
                LazyVStack(spacing: 0) {
                    Picker("Order", selection: $model.timelineOrder.animation(reduceMotion ? nil : Motion.large)) {
                        Text("Book order").tag(TimelineOrder.book)
                        Text("As it happened").tag(TimelineOrder.happened)
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom, 10)

                    if model.reminder.shouldShow(at: .now), let url = AppConfig.writeReviewURL {
                        reviewCard(url)
                            .padding(.bottom, 10)
                            .transition(reduceMotion ? .opacity : .move(edge: .trailing).combined(with: .opacity))
                    }

                    let events = Timeline.sorted(Timeline.events, by: order)
                    ForEach(events) { event in
                        let index = events.firstIndex(of: event) ?? 0
                        HStack(alignment: .top, spacing: 12) {
                            rail(event, index: index)
                            Group {
                                if Access.canOpen(book: event.book, unlocked: store.unlocked) {
                                    NavigationLink(value: event) { row(event, locked: false) }
                                        .zoomSource(event.id, in: zoom)
                                } else {
                                    Button { showPaywall = true } label: { row(event, locked: true) }
                                }
                            }
                            .buttonStyle(CardPressStyle())
                            .padding(.bottom, 10)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .arrives(model.timelineRevealed, delay: Double(min(index, 5)) * 0.07)
                    }
                }
                .padding(16)
            }
            .onAppear { model.timelineRevealed = true }
            .sensoryFeedback(.selection, trigger: order)
            .background(Theme.background)
            .navigationTitle("Timeline")
            .toolbar {
                Button { showSettings = true } label: { Image(systemName: "gearshape") }
                    .accessibilityLabel("Settings")
            }
            .navigationDestination(for: TimelineEvent.self) { event in
                EventDetail(event: event).zoomDestination(event.id, in: zoom)
            }
            .sheet(isPresented: $showSettings) { SettingsScreen() }
            .sheet(isPresented: $showPaywall) { PaywallScreen() }
        }
    }

    /// The gold rail runs down the list and draws itself the first time.
    private func rail(_ event: TimelineEvent, index: Int) -> some View {
        let isFlashback = order == .book && event.flashbackNote != nil
        return ZStack(alignment: .top) {
            Rectangle()
                .fill(Theme.gold.opacity(0.5))
                .frame(width: 3)
                .scaleEffect(y: model.timelineRevealed || reduceMotion ? 1 : 0, anchor: .top)
                .animation(Motion.trace.delay(Double(min(index, 5)) * 0.12), value: model.timelineRevealed)
            Circle()
                .fill(isFlashback ? Theme.copper : Theme.gold)
                .frame(width: 13, height: 13)
                .padding(.top, 20)
        }
        .frame(width: 13)
        .accessibilityHidden(true)
    }

    private func row(_ event: TimelineEvent, locked: Bool) -> some View {
        let isFlashback = order == .book && event.flashbackNote != nil
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(isFlashback ? "\(event.localYear)   ↺ \(String(localized: "FLASHBACK"))" : event.localYear)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isFlashback ? Theme.copper : Theme.gold)
                Spacer()
                if locked { Image(systemName: "lock").foregroundStyle(Theme.muted) }
            }
            Text(LocalizedStringKey(event.title)).font(.system(.headline, design: .serif)).foregroundStyle(Theme.text)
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
                Button("Not now") { withAnimation(Motion.medium) { model.dismissReviewCard() } }.buttonStyle(.borderless)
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
            HeroPainting(name: event.painting, height: 260)
            VStack(alignment: .leading, spacing: 16) {
                Text(event.localYear).font(.caption.weight(.semibold)).foregroundStyle(Theme.copper)
                Text(LocalizedStringKey(event.title)).font(Theme.title(28)).foregroundStyle(Theme.heading)
                Ornament(width: 160)
                if let verse = model.scripture.verse(event.keyReference) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(verbatim: "“\(verse.text)”").font(Theme.body).italic().lineSpacing(5)
                        Text(verbatim: verse.reference).font(.caption.weight(.semibold)).foregroundStyle(Theme.gold)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .environment(\.layoutDirection, .leftToRight)
                }
                if let note = event.flashbackNote {
                    Label("Why the jump", systemImage: "arrow.uturn.backward").font(.headline)
                    Text(LocalizedStringKey(note)).font(Theme.body)
                }
                if let id = event.placeID, let place = Place.all.first(where: { $0.id == id }) {
                    Button { model.showPlace(id) } label: {
                        Label("\(localized(place.name)): see on the atlas", systemImage: "map").cardStyle()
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
        // The tab bar would cover the Read button when a long title pushes it down.
        .toolbar(.hidden, for: .tabBar)
    }
}

extension TimelineEvent {
    /// The painting shown at the top of each event.
    var painting: String {
        switch id {
        case "lehi", "enos", "zeniff", "flee": "dawn"
        case "ship", "jared": "voyage"
        case "dream", "christ": "tree"
        case "words", "moroni": "plates"
        case "mosiah1", "benjamin", "samuel": "painting05"
        default: "painting01"
        }
    }
}

/// Looks up text that lives in the data, such as a place name, in the app's language.
func localized(_ text: String) -> String {
    String(localized: String.LocalizationValue(text))
}

extension TimelineEvent {
    // The year goes in as text, so it is never grouped as "2,200".
    var localYear: String { year < 0 ? String(localized: "c. \(String(-year)) BC") : String(localized: "c. AD \(String(year))") }
}
