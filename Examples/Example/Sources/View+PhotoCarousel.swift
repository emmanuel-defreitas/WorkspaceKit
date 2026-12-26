import SwiftUI
import WorkspaceUI

/// The sample library keeps each pane's position when it moves or resizes.
struct PhotoCarousel: View {
    @Binding var selection: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let photos = [
        (title: "Earthrise", file: "AS08-14-2383"),
        (title: "Earth from space", file: "AS08-16-2593"),
        (title: "Lunar far side", file: "AS08-17-2670")
    ]

    /// The height of the bottom band sampled for the floating controls.
    private static let detectionBandHeight: CGFloat = 72

    var body: some View {
        // The photos stay full bleed under the pane header: the adaptive title reads
        // the pixels behind it, so the carousel opts out of the header's top inset.
        carousel.ignoresSafeArea(.container, edges: .top)
    }

    private var carousel: some View {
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
            .overlay(alignment: .bottom) {
                CarouselControls(
                    title: photos[selection].title,
                    position: selection + 1,
                    count: photos.count,
                    advance: advance(by:)
                )
            }
            .autoSampleBackgroundScheme(detectionRect: CGRect(
                x: 0,
                y: max(pane.size.height - Self.detectionBandHeight, 0),
                width: pane.size.width,
                height: Self.detectionBandHeight
            ))
        }
    }

    private var page: Binding<Int?> {
        Binding(
            get: { selection },
            set: { if let index = $0 { selection = index } }
        )
    }

    private func advance(by offset: Int) {
        withAnimation(reduceMotion ? nil : .snappy) {
            selection = (selection + offset + photos.count) % photos.count
        }
    }
}

/// Floating controls that adapt their foreground contrast to the photo behind them.
private struct CarouselControls: View {
    let title: String
    let position: Int
    let count: Int
    let advance: (Int) -> Void

    @Environment(\.dynamicBackgroundScheme) private var backgroundScheme

    var body: some View {
        HStack {
            Button("Previous photo", systemImage: "chevron.left") { advance(-1) }
            Spacer(minLength: 4)
            VStack(spacing: 4) {
                Text(title).font(.headline).lineLimit(1)
                Text("NASA · \(position) / \(count)").font(.caption.monospacedDigit())
            }
            .foregroundStyle(backgroundScheme == .dark ? Color.white : Color.black)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 4)
            Button("Next photo", systemImage: "chevron.right") { advance(1) }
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
        // After .background, so the glass buttons and the material's
        // light/dark variant both follow the sampled scheme.
        .colorScheme(backgroundScheme)
    }
}
