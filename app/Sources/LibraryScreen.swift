import AtlasCore
import SafariServices
import SwiftUI

/// An official book or music source. Nothing is copied into the app; each opens the
/// publisher's own page, where their books are read and their recordings are played.
struct OfficialSource: Identifiable, Hashable {
    let title: String
    let detail: String
    let symbol: String
    let url: URL
    var id: URL { url }

    private init(_ title: String, _ detail: String, _ symbol: String, _ address: String) {
        self.title = title
        self.detail = detail
        self.symbol = symbol
        // The Church's pages open in the app's own language where they have it.
        var language = GospelLibrary.language(for: Bundle.main.preferredLocalizations.first ?? "en")
        // The conference music page exists only in English and Korean.
        if address.contains("conference-music"), language != "kor" { language = "eng" }
        url = URL(string: address.replacingOccurrences(of: "lang=eng", with: "lang=\(language)"))!
    }

    static let music: [OfficialSource] = [
        .init("The Tabernacle Choir", "Performances on the choir's own channel", "music.mic",
              "https://www.youtube.com/TheTabernacleChoir"),
        .init("Hymns", "Words, sheet music and recordings", "music.note.list",
              "https://www.churchofjesuschrist.org/media/music/collections/hymns?lang=eng"),
        .init("Children's Songbook", "Songs for home and family", "figure.and.child.holdinghands",
              "https://www.churchofjesuschrist.org/media/music/collections/childrens-songbook?lang=eng"),
        .init("General Conference music", "Choirs from each conference", "waveform",
              "https://www.churchofjesuschrist.org/study/music/conference-music?lang=eng")
    ]

    static let books: [OfficialSource] = [
        .init("Scriptures", "The current edition, with study helps", "books.vertical",
              "https://www.churchofjesuschrist.org/study/scriptures?lang=eng"),
        .init("General Conference", "Talks from 1971 to today", "text.book.closed",
              "https://www.churchofjesuschrist.org/study/general-conference?lang=eng"),
        .init("Gospel Library app", "The official study app on the App Store", "arrow.down.app",
              "https://apps.apple.com/app/gospel-library/id598329798")
    ]
}

struct WebPage: Identifiable {
    let url: URL
    var id: URL { url }
}

struct LibraryScreen: View {
    @Environment(NarrationPlayer.self) private var narration
    @State private var showPlayer = false
    @State private var open: OfficialSource?
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HeroPainting(name: "hall", height: 230)
                    narrationCard
                    section("Choirs and hymns", OfficialSource.music)
                    Ornament().padding(.vertical, 6)
                    section("Official books", OfficialSource.books)
                    Text("These open the official sites. Their books and recordings belong to their owners. This app is not affiliated with or endorsed by The Church of Jesus Christ of Latter-day Saints.")
                        .font(.caption).foregroundStyle(Theme.muted)
                        .padding(.horizontal, 20).padding(.vertical, 12)
                }
            }
            .background(Theme.background)
            .navigationTitle("Listen & Read")
            .sheet(item: $open) { SafariView(url: $0.url).ignoresSafeArea() }
            .sheet(isPresented: $showPlayer) { PlayerScreen() }
            .onAppear {
                if Shot.name == "player" {
                    narration.play(NarrationSection.all[0], autoplay: false)
                    showPlayer = true
                }
            }
        }
    }

    private var narrationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Hear the whole record").font(Theme.title(22)).foregroundStyle(Theme.heading)
            // The player is read first, so this view redraws when it closes.
            if narration.section == nil, let last = narration.lastHeard {
                Button("Continue: \(last.title)") { narration.play(last) }
                    .buttonStyle(GoldButtonStyle())
            }
            NavigationLink { NarrationList() } label: {
                HStack(spacing: 14) {
                    Image(systemName: "headphones")
                        .font(.title3).foregroundStyle(Theme.gold)
                        .frame(width: 44, height: 44)
                        .background(Theme.raised, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Narrated scriptures").font(.system(.headline, design: .serif)).foregroundStyle(Theme.text)
                        Text("60 parts, 26 hours, read by real people").font(.caption).foregroundStyle(Theme.muted)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(Theme.muted)
                }
                .cardStyle()
            }
            .buttonStyle(CardPressStyle())
        }
        .padding(.horizontal, 16).padding(.bottom, 8)
    }

    private func section(_ title: LocalizedStringKey, _ sources: [OfficialSource]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Theme.title(22)).foregroundStyle(Theme.heading)
            ForEach(sources) { source in
                Button {
                    // App Store links go to the App Store itself, not the in-app browser.
                    if source.url.host == "apps.apple.com" { openURL(source.url) } else { open = source }
                } label: { row(source) }
                    .buttonStyle(CardPressStyle())
                    .softScroll()
            }
        }
        .padding(.horizontal, 16)
    }

    private func row(_ source: OfficialSource) -> some View {
        HStack(spacing: 14) {
            Image(systemName: source.symbol)
                .font(.title3)
                .foregroundStyle(Theme.gold)
                .frame(width: 44, height: 44)
                .background(Theme.raised, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizedStringKey(source.title)).font(.system(.headline, design: .serif)).foregroundStyle(Theme.text)
                Text(LocalizedStringKey(source.detail)).font(.caption).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Theme.muted)
        }
        .cardStyle()
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
