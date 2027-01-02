import Foundation

public struct Verse: Identifiable, Hashable, Sendable {
    public let book: String
    public let chapter: Int
    public let verse: Int
    public let text: String

    public var id: String { "\(book) \(chapter):\(verse)" }
    public var reference: String { id }

    /// The text from a little before the first word searched for, so the match is on screen.
    public func excerpt(for query: String, lead: Int = 50) -> String {
        guard let word = query.split(separator: " ").first,
              let match = text.range(of: word, options: [.caseInsensitive, .diacriticInsensitive]),
              text.distance(from: text.startIndex, to: match.lowerBound) > lead else { return text }
        var start = text.index(match.lowerBound, offsetBy: -lead)
        // Begin at a whole word.
        if let space = text[start..<match.lowerBound].firstIndex(of: " ") { start = text.index(after: space) }
        return "…" + text[start...]
    }

    public init(book: String, chapter: Int, verse: Int, text: String) {
        self.book = book
        self.chapter = chapter
        self.verse = verse
        self.text = text
    }
}

/// Holds the bundled text. The file is tab separated: book, chapter, verse, text.
public struct Scripture: Sendable {
    public let verses: [Verse]

    public init(verses: [Verse]) { self.verses = verses }

    public init(tsv: String) {
        verses = tsv.split(whereSeparator: \.isNewline).compactMap { line in
            let parts = line.split(separator: "\t", maxSplits: 3).map(String.init)
            guard parts.count == 4, let chapter = Int(parts[1]), let verse = Int(parts[2]) else { return nil }
            return Verse(book: parts[0], chapter: chapter, verse: verse, text: parts[3])
        }
    }

    public var books: [String] {
        let present = Set(verses.map(\.book))
        return Books.all.filter(present.contains)
    }

    public func chapters(in book: String) -> [Int] {
        Set(verses.lazy.filter { $0.book == book }.map(\.chapter)).sorted()
    }

    public func verses(book: String, chapter: Int) -> [Verse] {
        verses.filter { $0.book == book && $0.chapter == chapter }
    }

    public func verse(_ reference: String) -> Verse? {
        verses.first { $0.id == reference }
    }

    /// Case and accent insensitive. Every word in the query must appear.
    public func search(_ query: String, limit: Int = 100) -> [Verse] {
        let words = query.split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }
        var hits: [Verse] = []
        for verse in verses where words.allSatisfy({
            verse.text.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }) {
            hits.append(verse)
            if hits.count == limit { break }
        }
        return hits
    }
}
