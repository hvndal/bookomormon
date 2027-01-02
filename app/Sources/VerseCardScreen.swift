import AtlasCore
import SwiftUI

enum CardShape: String, CaseIterable {
    case square = "Square", story = "Story"
    var size: CGSize { self == .square ? CGSize(width: 360, height: 360) : CGSize(width: 360, height: 640) }
}

let cardPaintings = ["dawn", "voyage", "tree", "plates", "coast", "river", "valley", "sea", "painting01", "painting04", "painting07", "painting09"]

struct VerseCard: View {
    let verse: Verse
    let painting: String
    let shape: CardShape

    var body: some View {
        ZStack {
            Image(painting).resizable().scaledToFill()
                .frame(width: shape.size.width, height: shape.size.height).clipped()
            Color.black.opacity(0.4)
            VStack(spacing: 12) {
                Text("“\(verse.text)”")
                    .font(.system(size: 26, design: .serif)).italic()
                    .minimumScaleFactor(0.4)
                    .multilineTextAlignment(.center)
                Text(verse.reference).font(.system(size: 14, weight: .semibold, design: .serif))
            }
            .foregroundStyle(.white)
            .padding(32)
            .padding(.bottom, 24)
            VStack(spacing: 3) {
                Spacer()
                Image("ornament").renderingMode(.template).resizable().scaledToFit()
                    .frame(width: 96)
                // Letter spacing would pull apart joined scripts such as Arabic and Devanagari.
                Text(AppConfig.name.localizedUppercase)
                    .font(.system(size: 11, weight: .semibold, design: .serif))
                    .tracking(AppConfig.name.unicodeScalars.allSatisfy { $0.value < 0x530 } ? 3 : 0)
            }
            .foregroundStyle(.white.opacity(0.9))
            .padding(.bottom, 14)
        }
        .frame(width: shape.size.width, height: shape.size.height)
    }
}

struct VerseCardScreen: View {
    let verse: Verse
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var painting = "tree"
    @State private var shape = Shot.name == "story" ? CardShape.story : .square
    @State private var rendered: Image?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Scale the card to whatever room is left, so the controls never leave the screen.
                GeometryReader { geo in
                    let scale = min(geo.size.width / shape.size.width, geo.size.height / shape.size.height)
                    VerseCard(verse: verse, painting: painting, shape: shape)
                        .id(painting)
                        .transition(.opacity)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .scaleEffect(scale)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(cardPaintings, id: \.self) { name in
                            Button { withAnimation(Motion.medium) { painting = name } } label: {
                                Painting(name: name).frame(width: 72, height: 72)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12)
                                        .stroke(Theme.gold, lineWidth: painting == name ? 3 : 0))
                            }
                            .buttonStyle(CardPressStyle())
                            .accessibilityLabel("Painting")
                        }
                    }
                }
                Picker("Shape", selection: $shape.animation(reduceMotion ? nil : Motion.medium)) {
                    ForEach(CardShape.allCases, id: \.self) { Text(LocalizedStringKey($0.rawValue)).tag($0) }
                }
                .pickerStyle(.segmented)
                if let rendered {
                    ShareLink(item: rendered, preview: SharePreview(verse.reference, image: rendered)) {
                        Text("Share")
                    }
                    .buttonStyle(GoldButtonStyle())
                }
            }
            .padding(24)
            .background(Theme.background)
            .sensoryFeedback(.selection, trigger: painting)
            .navigationTitle("Verse card")
            .toolbar { Button("Done") { dismiss() } }
            .onChange(of: "\(painting)-\(shape.rawValue)", initial: true) { render() }
        }
    }

    @MainActor private func render() {
        let renderer = ImageRenderer(content: VerseCard(verse: verse, painting: painting, shape: shape))
        renderer.scale = 3
        rendered = renderer.uiImage.map(Image.init(uiImage:))
    }
}
