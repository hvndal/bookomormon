import AtlasCore
import SwiftUI
import WidgetKit

struct VerseEntry: TimelineEntry {
    let date: Date
    let text: String
    let reference: String

    /// Short verses, one a day.
    private static let references = [
        "2 Nephi 2:25", "Mosiah 2:17", "Alma 37:6", "3 Nephi 14:7", "Alma 32:21", "2 Nephi 9:29",
        "Moroni 10:5", "Alma 37:35", "3 Nephi 12:16", "Jacob 2:18", "Enos 1:12", "Alma 34:32",
        "3 Nephi 13:21", "Alma 7:24", "Mosiah 4:15", "1 Nephi 11:17", "Moroni 7:47", "Alma 38:12",
        "3 Nephi 12:9", "2 Nephi 4:16", "Alma 41:10", "3 Nephi 14:12", "Jacob 6:12", "Alma 5:14",
        "3 Nephi 13:33", "3 Nephi 12:44"
    ]

    /// The words come from the bundled text, so they follow whichever edition ships.
    private static let verses: [Verse] = {
        guard let url = Bundle.main.url(forResource: "scripture", withExtension: "tsv"),
              let tsv = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        let scripture = Scripture(tsv: tsv)
        return references.compactMap { scripture.verse($0) }
    }()

    static func forDay(_ date: Date) -> VerseEntry {
        // One count for everyone: a Thai or Arabic phone's own calendar would pick a different verse.
        let day = Calendar(identifier: .gregorian).ordinality(of: .day, in: .era, for: date) ?? 0
        guard !verses.isEmpty else {
            return VerseEntry(date: date, text: "Adam fell that men might be; and men are, that they might have joy.",
                              reference: "2 Nephi 2:25")
        }
        let verse = verses[day % verses.count]
        return VerseEntry(date: date, text: verse.text, reference: verse.reference)
    }
}

/// What the widget shows. The app also draws it when the store screenshots are taken.
struct VerseOfDayContent: View {
    let entry: VerseEntry
    let small: Bool
    /// False on the lock screen, where the system supplies the colours.
    var onPainting = true

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.text)
                .font(.system(small ? .footnote : .body, design: .serif)).italic()
                .minimumScaleFactor(0.6)
            Spacer(minLength: 0)
            Text(entry.reference).font(.caption2.weight(.semibold))
                .foregroundStyle(onPainting ? Color(red: 0.96, green: 0.86, blue: 0.62) : Color.primary)
        }
        .foregroundStyle(onPainting ? Color.white : Color.primary)
        .shadow(color: .black.opacity(onPainting ? 0.5 : 0), radius: 2, y: 1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// A sunrise behind the verse, dimmed enough to read over.
struct VerseOfDayBackground: View {
    var body: some View {
        Image("widget-dawn")
            .resizable()
            .scaledToFill()
            .overlay(LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.35)],
                                    startPoint: .top, endPoint: .bottom))
    }
}
