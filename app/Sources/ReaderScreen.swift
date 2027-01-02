import AtlasCore
import StoreKit
import SwiftUI
import UIKit

struct ReaderScreen: View {
    @Environment(AppModel.self) private var model
    private var query: String { model.searchQuery }

    var body: some View {
        @Bindable var model = model
        NavigationStack(path: $model.readPath) {
            List {
                if query.isEmpty {
                    Painting(name: "desk")
                        .frame(height: 150)
                        .listRowInsets(EdgeInsets())
                    ForEach(model.scripture.books, id: \.self) { book in
                        DisclosureGroup {
                            ForEach(model.scripture.chapters(in: book), id: \.self) { chapter in
                                NavigationLink("Chapter \(chapter)", value: ChapterRef(book: book, chapter: chapter))
                            }
                        } label: {
                            Text(book).font(.system(.headline, design: .serif))
                        }
                    }
                } else {
                    let hits = model.scripture.search(query)
                    if hits.isEmpty {
                        ContentUnavailableView("Lost in the wilderness?", systemImage: "safari",
                                               description: Text("No verse matches “\(query)”. Check the spelling."))
                    }
                    ForEach(hits) { verse in
                        NavigationLink(value: ChapterRef(book: verse.book, chapter: verse.chapter)) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(verse.reference).font(.caption.weight(.semibold)).foregroundStyle(Theme.gold)
                                Text(highlighted(verse.excerpt(for: query))).font(.system(.body, design: .serif)).lineLimit(4)
                            }
                            // The scripture text is English, so it reads left to right everywhere.
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .environment(\.layoutDirection, .leftToRight)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Read")
            .searchable(text: $model.searchQuery, isPresented: $model.searching, prompt: "Search every verse")
            .navigationDestination(for: ChapterRef.self) { ChapterView(ref: $0) }
        }
    }
}

extension ReaderScreen {
    /// The words searched for, picked out in gold.
    fileprivate func highlighted(_ text: String) -> AttributedString {
        var result = AttributedString(text)
        for word in query.split(separator: " ") {
            var from = result.startIndex
            while from < result.endIndex,
                  let match = result[from...].range(of: word, options: [.caseInsensitive, .diacriticInsensitive]) {
                result[match].foregroundColor = Theme.gold
                result[match].font = .system(.body, design: .serif).bold()
                from = match.upperBound
            }
        }
        return result
    }
}

struct ChapterView: View {
    let ref: ChapterRef
    @Environment(AppModel.self) private var model
    @Environment(NarrationPlayer.self) private var narration
    @Environment(\.requestReview) private var requestReview
    @AppStorage("textSize") private var textSize = 20.0
    @AppStorage("askedForReview") private var askedForReview = false
    @State private var official: WebPage?
    @State private var cardVerse: Verse?
    @State private var copies = 0
    @State private var showCopied = false
    @State private var hideCopied: Task<Void, Never>?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                if !AppConfig.textEditionVerified && Shot.name.isEmpty {
                    Text("Preview text. The edition has not been checked yet.")
                        .font(.caption).foregroundStyle(Theme.copper)
                }
                // Numbers stay as the English text writes them.
                Text("\(ref.book) \(String(ref.chapter))")
                    .font(Theme.title(28)).foregroundStyle(Theme.heading)
                    .frame(maxWidth: .infinity)
                Ornament(width: 170).padding(.bottom, 4)
                chapterActions
                ForEach(model.scripture.verses(book: ref.book, chapter: ref.chapter)) { verse in
                    Text("\(String(verse.verse))  \(verse.text)")
                        .font(.system(size: textSize, design: .serif))
                        .lineSpacing(6)
                        // The scripture text is English, so it reads left to right everywhere.
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .environment(\.layoutDirection, .leftToRight)
                        .contextMenu {
                            Button("Make a verse card", systemImage: "photo") { cardVerse = verse }
                            Button("Copy verse", systemImage: "doc.on.doc") {
                                UIPasteboard.general.string = "\(verse.text) (\(verse.reference))"
                                copied()
                            }
                        }
                }
                Text("Press and hold a verse to share it.").font(.caption).foregroundStyle(Theme.muted)
            }
            .padding(24)
            .foregroundStyle(Theme.text)
        }
        .background(Theme.background)
        .navigationTitle("\(ref.book) \(String(ref.chapter))")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: model.wantsCard, initial: true) { _, wanted in
            guard wanted else { return }
            cardVerse = model.scripture.verse("2 Nephi 2:25")
            model.wantsCard = false
        }
        .sheet(item: $cardVerse, onDismiss: askForReview) { VerseCardScreen(verse: $0) }
        .sheet(item: $official) { SafariView(url: $0.url).ignoresSafeArea() }
        .overlay(alignment: .bottom) {
            if showCopied {
                Label("Copied", systemImage: "checkmark")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Theme.surface, in: Capsule())
                    .padding(.bottom, 24)
                    .transition(.opacity)
            }
        }
        .sensoryFeedback(.success, trigger: copies)
        .onAppear {
            if Shot.name == "card" || Shot.name == "story" { cardVerse = model.scripture.verse("2 Nephi 2:25") }
            if Shot.name == "chapter", let part = NarrationSection.containing(book: ref.book, chapter: ref.chapter) {
                narration.play(part, autoplay: false)
            }
        }
    }

    /// Hear the chapter read aloud, or read it in your own language on the official site.
    @ViewBuilder private var chapterActions: some View {
        VStack(spacing: 10) {
            if let part = NarrationSection.containing(book: ref.book, chapter: ref.chapter) {
                let playing = narration.section == part && (narration.isPlaying || narration.isLoading)
                Button {
                    narration.section == part ? narration.toggle() : narration.play(part)
                } label: {
                    Label {
                        if playing { Text("Pause") } else { Text("Listen: \(part.title)") }
                    } icon: {
                        Image(systemName: playing ? "pause.fill" : "headphones")
                    }
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
            }
            let language = Bundle.main.preferredLocalizations.first ?? "en"
            if !language.hasPrefix("en"),
               let url = GospelLibrary.chapterURL(book: ref.book, chapter: ref.chapter, localization: language) {
                Button("Read this chapter in your language (official site)") { official = WebPage(url: url) }
                    .font(.footnote)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 6)
    }

    /// Apple's own rating prompt, once, after someone has used the app on several days.
    private func askForReview() {
        guard !askedForReview, Shot.name.isEmpty,
              model.reminder.activeDays.count >= ReviewReminder.minimumActiveDays else { return }
        askedForReview = true
        requestReview()
    }

    private func copied() {
        copies += 1
        withAnimation(Motion.small) { showCopied = true }
        hideCopied?.cancel()
        hideCopied = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.small) { showCopied = false }
        }
    }
}
