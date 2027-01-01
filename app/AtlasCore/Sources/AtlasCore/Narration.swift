import Foundation

/// The LibriVox recording of the book: public domain, read by volunteers, hosted by the Internet Archive.
/// Each part covers several chapters, in reading order.
public struct NarrationSection: Identifiable, Hashable, Sendable {
    public struct Part: Hashable, Sendable {
        public let book: String
        public let chapters: ClosedRange<Int>
    }

    /// 1...60, matching the file names of the recording.
    public let id: Int
    public let parts: [Part]
    public let seconds: Int

    public var title: String {
        parts.map { part in
            let range = part.chapters
            return range.count == 1 ? "\(part.book) \(range.lowerBound)"
                : "\(part.book) \(range.lowerBound)–\(range.upperBound)"
        }.joined(separator: ", ")
    }

    public var url: URL {
        let number = id < 10 ? "0\(id)" : "\(id)"
        return URL(string: "https://archive.org/download/bookofmormon_1401_librivox/bookofmormon_\(number)_smith_64kb.mp3")!
    }

    public static func containing(book: String, chapter: Int) -> NarrationSection? {
        all.first { section in section.parts.contains { $0.book == book && $0.chapters.contains(chapter) } }
    }

    private static func make(_ seconds: Int, _ parts: (String, ClosedRange<Int>)...) -> (Int, [Part]) {
        (seconds, parts.map { Part(book: $0.0, chapters: $0.1) })
    }

    public static let all: [NarrationSection] = table.enumerated().map {
        NarrationSection(id: $0.offset + 1, parts: $0.element.1, seconds: $0.element.0)
    }

    private static let table: [(Int, [Part])] = [
        make(1446, ("1 Nephi", 1...4)),
        make(1373, ("1 Nephi", 5...10)),
        make(1249, ("1 Nephi", 11...13)),
        make(1544, ("1 Nephi", 14...16)),
        make(1508, ("1 Nephi", 17...19)),
        make(1014, ("1 Nephi", 20...22)),
        make(1698, ("2 Nephi", 1...3)),
        make(1416, ("2 Nephi", 4...7)),
        make(1792, ("2 Nephi", 8...11)),
        make(1299, ("2 Nephi", 12...17)),
        make(1163, ("2 Nephi", 18...23)),
        make(1757, ("2 Nephi", 24...27)),
        make(1773, ("2 Nephi", 28...33)),
        make(1309, ("Jacob", 1...4)),
        make(1789, ("Jacob", 5...7)),
        make(1238, ("Enos", 1...1), ("Jarom", 1...1), ("Omni", 1...1)),
        make(1883, ("Words of Mormon", 1...1), ("Mosiah", 1...3)),
        make(1394, ("Mosiah", 4...7)),
        make(1361, ("Mosiah", 8...11)),
        make(1337, ("Mosiah", 12...15)),
        make(1260, ("Mosiah", 16...19)),
        make(1320, ("Mosiah", 20...23)),
        make(1563, ("Mosiah", 24...27)),
        make(911, ("Mosiah", 28...29)),
        make(1254, ("Alma", 1...3)),
        make(2022, ("Alma", 4...7)),
        make(1378, ("Alma", 8...10)),
        make(1929, ("Alma", 11...13)),
        make(1890, ("Alma", 14...17)),
        make(1570, ("Alma", 18...20)),
        make(1682, ("Alma", 21...24)),
        make(1483, ("Alma", 25...28)),
        make(2302, ("Alma", 29...32)),
        make(914, ("Alma", 33...34)),
        make(1417, ("Alma", 35...37)),
        make(1160, ("Alma", 38...41)),
        make(1740, ("Alma", 42...45)),
        make(1490, ("Alma", 46...48)),
        make(1604, ("Alma", 49...51)),
        make(1729, ("Alma", 52...55)),
        make(1743, ("Alma", 56...58)),
        make(1949, ("Alma", 59...63)),
        make(1507, ("Helaman", 1...4)),
        make(1707, ("Helaman", 5...7)),
        make(1716, ("Helaman", 8...11)),
        make(1994, ("Helaman", 12...16)),
        make(1817, ("3 Nephi", 1...4)),
        make(1378, ("3 Nephi", 5...8)),
        make(1979, ("3 Nephi", 9...13)),
        make(1145, ("3 Nephi", 14...17)),
        make(1488, ("3 Nephi", 18...20)),
        make(1293, ("3 Nephi", 21...26)),
        make(1112, ("3 Nephi", 27...30)),
        make(2238, ("4 Nephi", 1...1), ("Mormon", 1...3)),
        make(2959, ("Mormon", 4...9)),
        make(1213, ("Ether", 1...4)),
        make(1394, ("Ether", 5...9)),
        make(1682, ("Ether", 10...13)),
        make(1924, ("Ether", 14...15), ("Moroni", 1...7)),
        make(1257, ("Moroni", 8...10))
    ]
}
