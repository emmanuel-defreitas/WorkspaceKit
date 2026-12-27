import SwiftUI
import WorkspaceUI

/// A photo plate whose caption adapts to the image it sits on.
///
/// The plate is a plain image, not a scroll view, so `BackgroundSchemeReader`
/// samples it through the hosting view, clipped to the plate's frame. The
/// closure hands back `.dark` over the lunar surface, so the caption renders
/// white; swap in a bright image and it flips to black.
struct PhotoPlate: View {
    let title: String
    let file: String

    var body: some View {
        BackgroundSchemeReader { scheme in
            Color.black
                .aspectRatio(2.6, contentMode: .fit)
                .overlay {
                    Image(nsImage: NSImage(named: file + ".jpg") ?? NSImage())
                        .resizable()
                        .scaledToFill()
                        .accessibilityLabel(title)
                }
                .overlay(alignment: .bottomLeading) {
                    Label("\(title)  /  NASA \(file)", systemImage: "camera")
                        .font(.caption.monospaced())
                        .foregroundStyle(scheme == .dark ? .white : .black)
                        .padding(10)
                        .accessibilityHidden(true)
                }
                .clipShape(.rect(cornerRadius: 10))
        }
    }
}

#Preview {
    PhotoPlate(title: "Lunar far side", file: "AS08-17-2670")
        .padding()
}
