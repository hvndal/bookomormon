import AtlasCore
import SwiftUI
import UIKit

struct ReaderScreen: View {
    @Environment(AppModel.self) private var model
    @State private var query = ""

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
                                Text(verse.text).font(.system(.body, design: .serif)).lineLimit(4)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Read")
            .searchable(text: $query, prompt: "Search every verse")
            .navigationDestination(for: ChapterRef.self) { ChapterView(ref: $0) }
        }
    }
}

struct ChapterView: View {
    let ref: ChapterRef
    @Environment(AppModel.self) private var model
    @AppStorage("textSize") private var textSize = 20.0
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
                Text("\(ref.book) \(ref.chapter)")
                    .font(Theme.title(28)).foregroundStyle(Theme.heading)
                    .frame(maxWidth: .infinity)
                Ornament(width: 170).padding(.bottom, 4)
                ForEach(model.scripture.verses(book: ref.book, chapter: ref.chapter)) { verse in
                    Text("\(verse.verse)  \(verse.text)")
                        .font(.system(size: textSize, design: .serif))
                        .lineSpacing(6)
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
        .navigationTitle("\(ref.book) \(ref.chapter)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $cardVerse) { VerseCardScreen(verse: $0) }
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
            if Shot.name == "card" { cardVerse = model.scripture.verse("2 Nephi 2:25") }
        }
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
