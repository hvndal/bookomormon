import SwiftUI
import WidgetKit

struct VerseEntry: TimelineEntry {
    let date: Date
    let text: String
    let reference: String

    private static let verses = [
        ("Adam fell that men might be; and men are, that they might have joy.", "2 Nephi 2:25"),
        ("When ye are in the service of your fellow beings ye are only in the service of your God.", "Mosiah 2:17"),
        ("By small and simple things are great things brought to pass.", "Alma 37:6")
    ]

    static func forDay(_ date: Date) -> VerseEntry {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        let verse = verses[day % verses.count]
        return VerseEntry(date: date, text: verse.0, reference: verse.1)
    }
}

/// What the widget shows. The app also draws it when the store screenshots are taken.
struct VerseOfDayContent: View {
    let entry: VerseEntry
    let small: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.text)
                .font(.system(small ? .footnote : .body, design: .serif)).italic()
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Text(entry.reference).font(.caption2.weight(.semibold)).foregroundStyle(Theme.gold)
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .leftToRight)
    }
}
