import SwiftUI

struct Artwork: Identifiable, Hashable {
    let id: String
    let title: String
    let credit: String

    static let all: [Artwork] = [
        .init(id: "dawn", title: "Morning in the wilderness", credit: "Made for this app with AI"),
        .init(id: "voyage", title: "The great waters", credit: "Made for this app with AI"),
        .init(id: "tree", title: "The tree and the rod", credit: "Made for this app with AI"),
        .init(id: "plates", title: "The record", credit: "Made for this app with AI"),
        .init(id: "painting00", title: "View on the Catskill, Early Autumn", credit: "Thomas Cole, 1836–37"),
        .init(id: "painting01", title: "The Mountain Ford", credit: "Thomas Cole, 1846"),
        .init(id: "painting02", title: "Tivoli", credit: "Sanford Robinson Gifford, 1870"),
        .init(id: "painting03", title: "Isola Bella in Lago Maggiore", credit: "Sanford Robinson Gifford, 1871"),
        .init(id: "painting04", title: "A Gorge in the Mountains", credit: "Sanford Robinson Gifford, 1862"),
        .init(id: "painting05", title: "The Valley of Wyoming", credit: "Jasper Francis Cropsey, 1865"),
        .init(id: "painting06", title: "Spring Blossoms, Montclair", credit: "George Inness, c. 1891"),
        .init(id: "painting07", title: "Delaware Water Gap", credit: "George Inness, 1861"),
        .init(id: "painting08", title: "The Aegean Sea", credit: "Frederic Edwin Church, c. 1877"),
        .init(id: "painting09", title: "Mountain Scene", credit: "Albert Bierstadt, 1880–90"),
        .init(id: "painting10", title: "Clouds", credit: "Thomas Cole, c. 1838"),
        .init(id: "painting11", title: "Lake George, Free Study", credit: "John Frederick Kensett, 1872")
    ]
}

struct GalleryScreen: View {
    @State private var selected: Artwork?
    @Namespace private var zoom

    var body: some View {
        NavigationStack {
            ScrollView {
                HStack(alignment: .top, spacing: 8) {
                    column(offset: 0, heights: [260, 170, 200])
                    column(offset: 1, heights: [160, 240, 170])
                }
                .padding(12)
                Text("Classic paintings are public domain, from The Metropolitan Museum of Art. Others were made for this app with AI.")
                    .font(.caption2).foregroundStyle(Theme.muted).padding(.bottom)
            }
            .background(Theme.background)
            .navigationTitle("The gallery")
            .fullScreenCover(item: $selected) { art in
                PaintingView(art: art).zoomDestination(art.id, in: zoom)
            }
        }
    }

    private func column(offset: Int, heights: [CGFloat]) -> some View {
        let items = Artwork.all.enumerated().filter { $0.offset % 2 == offset }.map(\.element)
        return VStack(spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.element) { index, art in
                Button { selected = art } label: {
                    Painting(name: art.id)
                        .frame(height: heights[index % heights.count])
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .zoomSource(art.id, in: zoom)
                }
                .buttonStyle(CardPressStyle())
                .accessibilityLabel("\(localized(art.title)), \(localized(art.credit))")
                .softScroll()
            }
        }
    }
}

struct PaintingView: View {
    let art: Artwork
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .bottom) {
            Painting(name: art.id).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 8) {
                Text(LocalizedStringKey(art.title)).font(Theme.title(22))
                Text(LocalizedStringKey(art.credit)).font(.caption)
                HStack {
                    ShareLink(item: Image(art.id), preview: SharePreview(localized(art.title), image: Image(art.id))) {
                        Text("Share or save")
                    }
                    .buttonStyle(GoldButtonStyle())
                    Button("Close") { dismiss() }.buttonStyle(.bordered).tint(.white)
                }
            }
            .foregroundStyle(.white)
            .padding(20)
            .background(.black.opacity(0.55))
        }
    }
}
