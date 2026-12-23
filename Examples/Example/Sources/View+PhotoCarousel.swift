import SwiftUI

/// The sample library keeps each pane's position when it moves or resizes.
struct PhotoCarousel: View {
    @Binding var selection: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let photos = [
        (title: "Earthrise", file: "AS08-14-2383"),
        (title: "Earth from space", file: "AS08-16-2593"),
        (title: "Lunar far side", file: "AS08-17-2670")
    ]

    var body: some View {
        GeometryReader { pane in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(photos.indices, id: \.self) { index in
                        let photo = photos[index]
                        Image(nsImage: NSImage(named: photo.file + ".jpg") ?? NSImage())
                            .resizable()
                            .scaledToFill()
                            .frame(width: pane.size.width, height: pane.size.height)
                            .clipped()
                            .accessibilityLabel(photo.title)
                    }
                }
                .scrollTargetLayout()
                .contentShape(Rectangle())
                .simultaneousGesture(
                    DragGesture(minimumDistance: 24).onEnded { drag in
                        guard abs(drag.translation.width) > abs(drag.translation.height) else { return }
                        advance(by: drag.translation.width < 0 ? 1 : -1)
                    }
                )
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: page, anchor: .center)
            .scrollIndicators(.hidden)
        }
        .overlay(alignment: .bottom) { controls }
    }

    private var page: Binding<Int?> {
        Binding(
            get: { selection },
            set: { if let index = $0 { selection = index } }
        )
    }

    private var controls: some View {
        HStack {
            Button("Previous photo", systemImage: "chevron.left") { advance(by: -1) }
            Spacer(minLength: 4)
            VStack(spacing: 4) {
                Text(photos[selection].title).font(.headline).lineLimit(1)
                Text("NASA · \(selection + 1) / \(photos.count)").font(.caption.monospacedDigit())
            }
            .foregroundStyle(.white)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 4)
            Button("Next photo", systemImage: "chevron.right") { advance(by: 1) }
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .padding(.horizontal, 16)
        .padding(.bottom, 14)
        .padding(.top, 28)
        .background {
            // A material blur that fades in over the photo, in place of a solid scrim.
            Rectangle()
                .fill(.ultraThinMaterial)
                .mask {
                    LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 0.45),
                        .init(color: .black, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
        }
    }

    private func advance(by offset: Int) {
        withAnimation(reduceMotion ? nil : .snappy) {
            selection = (selection + offset + photos.count) % photos.count
        }
    }
}
