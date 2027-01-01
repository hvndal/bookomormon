import AtlasCore
import SwiftUI

/// Links from the store's custom product pages, such as nephiteatlas://atlas or nephiteatlas://event/dream.
/// Anything that needs the unlock shows the paywall instead.
extension AppModel {
    func follow(_ url: URL, unlocked: Bool) {
        guard url.scheme == "nephiteatlas" else { return }
        let item = url.pathComponents.dropFirst().first ?? ""
        switch url.host() {
        case "journey", "chronological":
            timelineOrder = url.host() == "journey" ? .book : .happened
            timelinePath = []
            tab = .journey
        case "event":
            guard let event = Timeline.events.first(where: { $0.id == item }) else { return }
            guard Access.canOpen(book: event.book, unlocked: unlocked) else {
                wantsPaywall = true
                return
            }
            timelinePath = [event]
            tab = .journey
        case "atlas":
            tab = .atlas
        case "place":
            guard let place = Place.all.first(where: { $0.id == item }) else { return }
            if Access.canOpen(book: place.firstBook, unlocked: unlocked) { showPlace(item) } else { wantsPaywall = true }
        case "read":
            open(ChapterRef(book: "1 Nephi", chapter: 1))
        case "card":
            wantsCard = true
            open(ChapterRef(book: "2 Nephi", chapter: 2))
        case "search":
            readPath = []
            tab = .read
            searching = true
        case "listen":
            tab = .library
        case "gallery":
            tab = .gallery
        default:
            break
        }
    }
}
