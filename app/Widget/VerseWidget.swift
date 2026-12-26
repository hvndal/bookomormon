import SwiftUI
import WidgetKit

struct VerseEntry: TimelineEntry {
    let date: Date
    let text: String
    let reference: String
}

struct VerseProvider: TimelineProvider {
    private let verses = [
        ("Adam fell that men might be; and men are, that they might have joy.", "2 Nephi 2:25"),
        ("When ye are in the service of your fellow beings ye are only in the service of your God.", "Mosiah 2:17"),
        ("By small and simple things are great things brought to pass.", "Alma 37:6")
    ]

    private func entry(for date: Date) -> VerseEntry {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        let verse = verses[day % verses.count]
        return VerseEntry(date: date, text: verse.0, reference: verse.1)
    }

    func placeholder(in context: Context) -> VerseEntry { entry(for: .now) }

    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        completion(entry(for: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (WidgetKit.Timeline<VerseEntry>) -> Void) {
        let today = Calendar.current.startOfDay(for: .now)
        let entries = (0..<7).map { offset in
            entry(for: Calendar.current.date(byAdding: .day, value: offset, to: today) ?? today)
        }
        completion(WidgetKit.Timeline(entries: entries, policy: .atEnd))
    }
}

struct VerseWidgetView: View {
    let entry: VerseEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.text)
                .font(.system(family == .systemSmall ? .footnote : .body, design: .serif)).italic()
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Text(entry.reference).font(.caption2.weight(.semibold)).foregroundStyle(Theme.gold)
        }
        .foregroundStyle(Theme.text)
        .containerBackground(Theme.background, for: .widget)
    }
}

@main
struct VerseWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "VerseWidget", provider: VerseProvider()) { VerseWidgetView(entry: $0) }
            .configurationDisplayName("Verse of the day")
            .description("A verse each morning.")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
