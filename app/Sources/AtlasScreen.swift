import AtlasCore
import SwiftUI

struct AtlasScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    @State private var selected: Place?
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ZStack(alignment: .bottomLeading) {
                    RelativeMap()
                    ForEach(Place.all) { place in
                        pin(place)
                            .position(x: geo.size.width * place.x, y: geo.size.height * place.y)
                    }
                    Text("Relative layout, not a real-world map")
                        .font(.caption2)
                        .padding(8)
                        .background(Theme.surface, in: Capsule())
                        .padding(12)
                }
            }
            .navigationTitle("The Atlas")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selected) { PlaceSheet(place: $0).presentationDetents([.medium]) }
            .sheet(isPresented: $showPaywall) { PaywallScreen() }
            .onChange(of: model.focusedPlaceID, initial: true) { _, id in
                guard let id else { return }
                selected = Place.all.first { $0.id == id }
                model.focusedPlaceID = nil
            }
        }
    }

    private func pin(_ place: Place) -> some View {
        let open = Access.canOpen(book: place.firstBook, unlocked: store.unlocked)
        return Button {
            if open { selected = place } else { showPaywall = true }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: open ? "circle.fill" : "lock.fill").font(.caption2)
                Text(place.name).font(.system(.subheadline, design: .serif).weight(.semibold))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color(red: 0.98, green: 0.95, blue: 0.87).opacity(0.9), in: Capsule())
            .foregroundStyle(Color(red: 0.16, green: 0.13, blue: 0.09))
        }
    }
}

/// Schematic drawing: two seas, two lands joined by a narrow neck, and the River Sidon.
struct RelativeMap: View {
    var body: some View {
        Canvas { context, size in
            func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: size.width * x, y: size.height * y) }
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.river.opacity(0.3)))

            var land = Path()
            land.move(to: p(0.18, 0))
            land.addLine(to: p(0.84, 0))
            land.addCurve(to: p(0.56, 0.19), control1: p(0.87, 0.11), control2: p(0.76, 0.16))
            land.addCurve(to: p(0.59, 0.28), control1: p(0.54, 0.22), control2: p(0.54, 0.25))
            land.addCurve(to: p(0.84, 0.52), control1: p(0.76, 0.30), control2: p(0.88, 0.39))
            land.addCurve(to: p(0.76, 1), control1: p(0.88, 0.70), control2: p(0.76, 0.85))
            land.addLine(to: p(0.23, 1))
            land.addCurve(to: p(0.15, 0.48), control1: p(0.10, 0.82), control2: p(0.22, 0.62))
            land.addCurve(to: p(0.45, 0.28), control1: p(0.10, 0.36), control2: p(0.25, 0.30))
            land.addCurve(to: p(0.45, 0.19), control1: p(0.48, 0.25), control2: p(0.48, 0.22))
            land.addCurve(to: p(0.18, 0), control1: p(0.28, 0.17), control2: p(0.15, 0.11))
            context.fill(land, with: .color(Color(red: 0.90, green: 0.84, blue: 0.70)))
            context.stroke(land, with: .color(Theme.gold), lineWidth: 2)

            let wilderness = CGRect(x: size.width * 0.18, y: size.height * 0.72,
                                    width: size.width * 0.62, height: size.height * 0.07)
            context.fill(Path(ellipseIn: wilderness), with: .color(Color(red: 0.54, green: 0.60, blue: 0.36).opacity(0.7)))

            var river = Path()
            river.move(to: p(0.52, 0.71))
            river.addCurve(to: p(0.54, 0.36), control1: p(0.40, 0.59), control2: p(0.64, 0.48))
            context.stroke(river, with: .color(Color(red: 0.30, green: 0.58, blue: 0.66)),
                           style: StrokeStyle(lineWidth: 6, lineCap: .round))
        }
        .accessibilityLabel("Schematic map of the lands, north at the top")
    }
}

struct PlaceSheet: View {
    let place: Place
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(place.name).font(Theme.title(26)).foregroundStyle(Theme.heading)
                Text(place.summary).font(Theme.body)
                ForEach(Timeline.events.filter { $0.placeID == place.id }) { event in
                    Button("\(event.title) · \(event.chapterLabel)") {
                        dismiss()
                        model.open(ChapterRef(book: event.book, chapter: event.chapter))
                    }
                    .multilineTextAlignment(.leading)
                }
                Text("Placement follows the descriptions in the text, chiefly Alma 22:27–34.")
                    .font(.caption).foregroundStyle(Theme.muted)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Theme.text)
        .presentationBackground(Theme.surface)
    }
}
