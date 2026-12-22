import SwiftUI
import WebKit
import WorkspaceCore

struct SamplePane: View {
    let library: SampleLibrary
    let pane: Pane

    var body: some View {
        switch library.sample(for: pane) {
        case nil:
            TextEditor(text: Binding(
                get: { library.notes[pane.id] ?? "" },
                set: { library.notes[pane.id] = $0 }
            ))
            .scrollContentBackground(.hidden)
            .font(.body)
            .padding()
            .accessibilityLabel("Scratchpad")
        case .document:
            FieldNotes(text: Binding(
                get: { library.notes[pane.id] ?? FieldNotes.draft },
                set: { library.notes[pane.id] = $0 }
            ))
        case .images:
            ContactSheet(selection: Binding(
                get: { library.selections[pane.id] ?? 0 },
                set: { library.selections[pane.id] = $0 }
            ))
        case .web:
            MissionGuide()
        }
    }
}

private struct FieldNotes: View {
    @Binding var text: String

    static let draft = """
    The first thing I notice is how little of the frame the Earth takes up. A blue crescent, barely wider than my thumb, hangs above a horizon the color of ash.

    The foreground is all texture. Each crater holds a pocket of shadow. Above it, the black sky gives the eye no sense of distance.

    For the print, keep the horizon low and leave the empty sky intact. Try the far side photograph on the facing page.
    """

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Label("FIELD JOURNAL   /   24 DEC 1968", systemImage: "pencil.line")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.tint)
                Text("Earthrise")
                    .font(.system(size: 40, weight: .semibold, design: .serif))
                TextField("Write a field note", text: $text, axis: .vertical)
                    .textFieldStyle(.plain)
                    .font(.system(size: 17, design: .serif))
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel("Editable field notes")
                Color.black
                    .aspectRatio(2.6, contentMode: .fit)
                    .overlay {
                        Image(nsImage: NSImage(named: "AS08-17-2670.jpg") ?? NSImage())
                            .resizable()
                            .scaledToFill()
                            .accessibilityLabel("Craters on the lunar far side")
                    }
                    .clipShape(.rect(cornerRadius: 10))
                Label("Lunar far side  /  NASA AS08-17-2670", systemImage: "camera")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: 580, alignment: .leading)
            .padding(26)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

private struct ContactSheet: View {
    @Binding var selection: Int
    private let photos = [
        ("Earthrise", "AS08-14-2383"),
        ("Earth from space", "AS08-16-2593"),
        ("Lunar far side", "AS08-17-2670")
    ]

    var body: some View {
        let photo = photos[selection]
        VStack(spacing: 0) {
            Color.black.overlay {
                Image(nsImage: NSImage(named: photo.1 + ".jpg") ?? NSImage())
                    .resizable()
                    .scaledToFit()
                    .accessibilityLabel(photo.0)
            }
            HStack {
                Button("Previous", systemImage: "chevron.left") {
                    selection = (selection + photos.count - 1) % photos.count
                }
                Spacer()
                VStack(spacing: 2) {
                    Text(photo.0).font(.headline)
                    Text("NASA · \(selection + 1) / \(photos.count)").font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Next", systemImage: "chevron.right") {
                    selection = (selection + 1) % photos.count
                }
            }
            .labelStyle(.iconOnly)
            .buttonBorderShape(.circle)
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
        }
    }
}

/// Only the bundled page and its photographs are needed. Preserve the current
/// anchor and scroll position when SwiftUI recomputes the surrounding pane.
private struct MissionGuide: NSViewRepresentable {
    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        if let url = Bundle.main.url(forResource: "mission", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {}
}
