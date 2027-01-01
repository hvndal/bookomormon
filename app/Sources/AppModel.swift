import AtlasCore
import Observation
import SwiftUI

enum AppTab: Hashable { case journey, atlas, read, library, gallery }

struct ChapterRef: Hashable {
    let book: String
    let chapter: Int
}

/// App name and release settings, all read from Info.plist so nothing is hard coded.
enum AppConfig {
    private static func value(_ key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
    }
    static var name: String { value("CFBundleDisplayName") }
    static var supportEmail: String { value("SupportEmail") }
    static var appStoreID: String { value("AppStoreID") }
    /// Set to true once a checked 1920-or-earlier edition is bundled.
    static let textEditionVerified = false

    static var writeReviewURL: URL? {
        appStoreID.isEmpty ? nil : URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")
    }
}

@Observable
final class AppModel {
    var tab: AppTab = .journey
    var readPath: [ChapterRef] = []
    var focusedPlaceID: String?
    var timelinePath: [TimelineEvent] = []
    var timelineOrder: TimelineOrder = .book
    var searchQuery = ""
    var searching = false
    /// Set by a link that asks for a verse card, or for something behind the unlock.
    var wantsCard = false
    var wantsPaywall = false
    /// First-arrival animations play once per launch, not on every return.
    var timelineRevealed = false
    var atlasRevealed = false
    private(set) var reminder: ReviewReminder

    let scripture: Scripture

    init() {
        let url = Bundle.main.url(forResource: "scripture", withExtension: "tsv")
        let tsv = url.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
        scripture = Scripture(tsv: tsv)
        let data = UserDefaults.standard.data(forKey: "reviewReminder")
        reminder = data.flatMap { try? JSONDecoder().decode(ReviewReminder.self, from: $0) } ?? ReviewReminder()
        #if DEBUG
        // Lets the build's screenshot step open a given tab: -startTab atlas|read|gallery
        switch UserDefaults.standard.string(forKey: "startTab") {
        case "atlas": tab = .atlas
        case "read": tab = .read
        case "gallery": tab = .gallery
        case "library": tab = .library
        default: break
        }
        if Shot.name == "chapter" { readPath = [ChapterRef(book: "1 Nephi", chapter: 1)] }
        if Shot.name == "card" || Shot.name == "story" { readPath = [ChapterRef(book: "2 Nephi", chapter: 2)] }
        if Shot.name == "search" { searchQuery = "faith" }
        if Shot.name == "chronological" { timelineOrder = .happened }
        if Shot.name.hasPrefix("event-"), let event = Timeline.events.first(where: { "event-\($0.id)" == Shot.name }) {
            timelinePath = [event]
        }
        #endif
    }

    func open(_ ref: ChapterRef) {
        readPath = [ref]
        tab = .read
    }

    func showPlace(_ id: String) {
        focusedPlaceID = id
        tab = .atlas
    }

    func recordOpen() { updateReminder { $0.recordOpen(at: .now) } }
    func dismissReviewCard() { updateReminder { $0.dismiss(at: .now) } }
    func markReviewPageOpened() { updateReminder { $0.openedReviewPage = true } }

    private func updateReminder(_ change: (inout ReviewReminder) -> Void) {
        change(&reminder)
        UserDefaults.standard.set(try? JSONEncoder().encode(reminder), forKey: "reviewReminder")
    }
}
