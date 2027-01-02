import SwiftUI
import WidgetKit

struct VerseProvider: TimelineProvider {
    func placeholder(in context: Context) -> VerseEntry { .forDay(.now) }

    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        completion(.forDay(.now))
    }

    func getTimeline(in context: Context, completion: @escaping (WidgetKit.Timeline<VerseEntry>) -> Void) {
        let today = Calendar.current.startOfDay(for: .now)
        let entries = (0..<7).map { offset in
            VerseEntry.forDay(Calendar.current.date(byAdding: .day, value: offset, to: today) ?? today)
        }
        completion(WidgetKit.Timeline(entries: entries, policy: .atEnd))
    }
}

struct VerseWidgetView: View {
    let entry: VerseEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if family == .accessoryRectangular {
            VerseOfDayContent(entry: entry, small: true, onPainting: false)
                .containerBackground(.clear, for: .widget)
        } else {
            VerseOfDayContent(entry: entry, small: family == .systemSmall)
                .containerBackground(for: .widget) { VerseOfDayBackground() }
        }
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
