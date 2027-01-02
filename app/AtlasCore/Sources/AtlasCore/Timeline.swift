public struct TimelineEvent: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    /// Negative is BC, positive is AD. Approximate.
    public let year: Int
    public let book: String
    public let chapter: Int
    /// The verse of that chapter shown on the event's page.
    public let keyVerse: Int
    /// Set when the book jumps backwards here; explains why.
    public let flashbackNote: String?
    public let placeID: String?

    public var yearLabel: String { year < 0 ? "c. \(-year) BC" : "c. AD \(year)" }
    public var chapterLabel: String { "\(book) \(chapter)" }
    public var keyReference: String { "\(book) \(chapter):\(keyVerse)" }
}

public enum TimelineOrder: String, CaseIterable, Sendable {
    case book, happened
}

public enum Timeline {
    public static func sorted(_ events: [TimelineEvent], by order: TimelineOrder) -> [TimelineEvent] {
        events.sorted {
            let a = (Books.index(of: $0.book) ?? 0, $0.chapter)
            let b = (Books.index(of: $1.book) ?? 0, $1.chapter)
            switch order {
            case .book: return a < b
            case .happened: return $0.year == $1.year ? a < b : $0.year < $1.year
            }
        }
    }

    // Sample content for version 1. Check dates and references against the chosen text before release.
    public static let events: [TimelineEvent] = [
        .init(id: "lehi", title: "Lehi's family leaves Jerusalem", year: -600, book: "1 Nephi", chapter: 2, keyVerse: 4, flashbackNote: nil, placeID: nil),
        .init(id: "dream", title: "Lehi dreams of the tree of life", year: -600, book: "1 Nephi", chapter: 8, keyVerse: 12, flashbackNote: nil, placeID: nil),
        .init(id: "ship", title: "Nephi builds a ship", year: -591, book: "1 Nephi", chapter: 17, keyVerse: 8, flashbackNote: nil, placeID: nil),
        .init(id: "flee", title: "Nephi's people separate and settle", year: -588, book: "2 Nephi", chapter: 5, keyVerse: 7, flashbackNote: nil, placeID: "nephi"),
        .init(id: "enos", title: "Enos prays in the forest", year: -420, book: "Enos", chapter: 1, keyVerse: 4, flashbackNote: nil, placeID: "nephi"),
        .init(id: "mosiah1", title: "Mosiah leads the people to Zarahemla", year: -200, book: "Omni", chapter: 1, keyVerse: 13, flashbackNote: nil, placeID: "zarahemla"),
        .init(id: "words", title: "Mormon adds a note between records", year: 385, book: "Words of Mormon", chapter: 1, keyVerse: 7, flashbackNote: "Mormon steps out of the story to explain why he is adding the small plates.", placeID: nil),
        .init(id: "benjamin", title: "King Benjamin speaks from a tower", year: -124, book: "Mosiah", chapter: 2, keyVerse: 17, flashbackNote: nil, placeID: "zarahemla"),
        .init(id: "zeniff", title: "Zeniff returns to the land of Nephi", year: -200, book: "Mosiah", chapter: 9, keyVerse: 1, flashbackNote: "Limhi has just been found. The book now opens his grandfather Zeniff's own record to show how these people got there.", placeID: "nephi"),
        .init(id: "liberty", title: "Captain Moroni raises the title of liberty", year: -73, book: "Alma", chapter: 46, keyVerse: 12, flashbackNote: nil, placeID: "zarahemla"),
        .init(id: "samuel", title: "Samuel preaches from the city wall", year: -6, book: "Helaman", chapter: 13, keyVerse: 4, flashbackNote: nil, placeID: "zarahemla"),
        .init(id: "christ", title: "Christ visits the people at Bountiful", year: 34, book: "3 Nephi", chapter: 11, keyVerse: 10, flashbackNote: nil, placeID: "bountiful"),
        .init(id: "jared", title: "The Jaredites cross the great waters", year: -2200, book: "Ether", chapter: 6, keyVerse: 8, flashbackNote: "Moroni abridges a far older record, so the story leaps back before Lehi.", placeID: nil),
        .init(id: "moroni", title: "Moroni seals up the record", year: 421, book: "Moroni", chapter: 10, keyVerse: 2, flashbackNote: nil, placeID: nil)
    ]
}
