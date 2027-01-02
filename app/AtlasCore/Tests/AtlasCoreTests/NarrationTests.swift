import XCTest
@testable import AtlasCore

final class NarrationTests: XCTestCase {
    func testEveryChapterIsReadExactlyOnce() {
        let chapters = ["1 Nephi": 22, "2 Nephi": 33, "Jacob": 7, "Enos": 1, "Jarom": 1, "Omni": 1,
                        "Words of Mormon": 1, "Mosiah": 29, "Alma": 63, "Helaman": 16, "3 Nephi": 30,
                        "4 Nephi": 1, "Mormon": 9, "Ether": 15, "Moroni": 10]
        XCTAssertEqual(NarrationSection.all.count, 60)
        for book in Books.all {
            for chapter in 1...chapters[book]! {
                let hits = NarrationSection.all.filter { section in
                    section.parts.contains { $0.book == book && $0.chapters.contains(chapter) }
                }
                XCTAssertEqual(hits.count, 1, "\(book) \(chapter)")
            }
        }
        let total = NarrationSection.all.flatMap(\.parts).reduce(0) { $0 + $1.chapters.count }
        XCTAssertEqual(total, chapters.values.reduce(0, +))
    }

    func testTitlesAndFiles() {
        XCTAssertEqual(NarrationSection.containing(book: "Enos", chapter: 1)?.title, "Enos 1, Jarom 1, Omni 1")
        XCTAssertEqual(NarrationSection.all[0].url.lastPathComponent, "bookofmormon_01_smith_64kb.mp3")
    }

    func testSearchExcerptKeepsTheMatchInView() {
        let long = Verse(book: "Alma", chapter: 1, verse: 1,
                         text: String(repeating: "and it came to pass that ", count: 6) + "they had Faith in him.")
        let excerpt = long.excerpt(for: "faith")
        XCTAssertTrue(excerpt.hasPrefix("…"))
        XCTAssertLessThan(excerpt.distance(from: excerpt.startIndex, to: excerpt.range(of: "Faith")!.lowerBound), 60)
        let short = Verse(book: "Jacob", chapter: 6, verse: 12, text: "O be wise; what can I say more?")
        XCTAssertEqual(short.excerpt(for: "wise"), short.text)
    }

    func testOfficialLinksFollowTheAppLanguage() {
        XCTAssertEqual(GospelLibrary.language(for: "zh-Hans"), "zhs")
        XCTAssertEqual(GospelLibrary.language(for: "zh-Hant"), "zho")
        XCTAssertEqual(GospelLibrary.language(for: "pt-BR"), "por")
        XCTAssertEqual(GospelLibrary.language(for: "en"), "eng")
        XCTAssertEqual(GospelLibrary.language(for: "ar"), "ara")
        XCTAssertEqual(GospelLibrary.language(for: "ms"), "msa")
        XCTAssertEqual(GospelLibrary.chapterURL(book: "Alma", chapter: 32, localization: "ja")?.absoluteString,
                       "https://www.churchofjesuschrist.org/study/scriptures/bofm/alma/32?lang=jpn")
    }
}
