import XCTest
@testable import AtlasCore

final class AtlasCoreTests: XCTestCase {
    let sample = Scripture(tsv: "1 Nephi\t1\t1\tI, Nephi, having been born of goodly parents\n2 Nephi\t2\t25\tmen are, that they might have joy\nbroken line")

    func testParsingSkipsBadLines() {
        XCTAssertEqual(sample.verses.count, 2)
        XCTAssertEqual(sample.books, ["1 Nephi", "2 Nephi"])
        XCTAssertEqual(sample.chapters(in: "2 Nephi"), [2])
        XCTAssertEqual(sample.verse("2 Nephi 2:25")?.verse, 25)
    }

    func testSearchNeedsEveryWord() {
        XCTAssertEqual(sample.search("JOY men").map(\.reference), ["2 Nephi 2:25"])
        XCTAssertTrue(sample.search("joy parents").isEmpty)
        XCTAssertTrue(sample.search("   ").isEmpty)
    }

    func testTimelineOrders() {
        let book = Timeline.sorted(Timeline.events, by: .book)
        XCTAssertEqual(book.first?.id, "lehi")
        XCTAssertEqual(book.last?.id, "moroni")
        let happened = Timeline.sorted(Timeline.events, by: .happened)
        XCTAssertEqual(happened.first?.id, "jared")
        XCTAssertEqual(happened.map(\.year), happened.map(\.year).sorted())
    }

    func testEveryReferenceIsValid() {
        let places = Set(Place.all.map(\.id))
        for event in Timeline.events {
            XCTAssertNotNil(Books.index(of: event.book), event.id)
            XCTAssertTrue(event.placeID.map(places.contains) ?? true, event.id)
        }
        XCTAssertEqual(Set(Timeline.events.map(\.id)).count, Timeline.events.count)
        XCTAssertTrue(Place.all.allSatisfy { Books.index(of: $0.firstBook) != nil })
    }

    func testFreeTierEndsAtEnos() {
        XCTAssertTrue(Access.canOpen(book: "Enos", unlocked: false))
        XCTAssertFalse(Access.canOpen(book: "Jarom", unlocked: false))
        XCTAssertTrue(Access.canOpen(book: "Ether", unlocked: true))
        XCTAssertFalse(ProductID.grantsUnlock(ProductID.casserole))
        XCTAssertTrue(ProductID.grantsUnlock(ProductID.ward))
    }

    func testReviewReminder() {
        var reminder = ReviewReminder()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let day: TimeInterval = 86_400
        for i in 0..<2 { reminder.recordOpen(at: start + Double(i) * day) }
        reminder.recordOpen(at: start + day)
        XCTAssertFalse(reminder.shouldShow(at: start + day))
        reminder.recordOpen(at: start + 2 * day)
        XCTAssertTrue(reminder.shouldShow(at: start + 2 * day))
        reminder.dismiss(at: start + 2 * day)
        XCTAssertFalse(reminder.shouldShow(at: start + 3 * day))
        XCTAssertTrue(reminder.shouldShow(at: start + 40 * day))
        reminder.dismiss(at: start + 40 * day)
        XCTAssertFalse(reminder.shouldShow(at: start + 400 * day))
    }
}
