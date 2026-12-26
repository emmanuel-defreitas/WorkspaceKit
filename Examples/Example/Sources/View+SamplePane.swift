import Inject
import SwiftUI
import WebKit
import WorkspaceCore
import WorkspaceKit
import WorkspaceUI

struct SamplePane: View {
    let library: SampleLibrary
    let pane: Pane

    @Environment(WorkspacePreferences.self) private var preferences: WorkspacePreferences?
    /// The latest value sampled by an `AutoSamplingScrollContainer` in this pane's
    /// content; panes without a sampler fall back to the system scheme.
    @State private var sampledScheme: ColorScheme?
    @Environment(\.colorScheme) private var colorScheme

    private var headerHeight: CGFloat {
        // Pinned headers publish their band as a safe-area bar, so content only
        // compensates for the hover header, which floats without an inset.
        preferences?.headerVisibility == .onHover ? PaneTheme.headerHeight : 0
    }

    var body: some View {
        content
            .onScrollBackgroundSchemeChange { scheme in
                sampledScheme = scheme
            }
            .paneTitle("\(pane.title) - current bg scheme = '\((sampledScheme ?? colorScheme) == .dark ? "dark" : "light")'")
    }

    @ViewBuilder
    private var content: some View {
        switch library.sample(for: pane) {
        case nil:
            TextEditor(text: Binding(
                get: { library.notes[pane.id] ?? "" },
                set: { library.notes[pane.id] = $0 }
            ))
            .scrollContentBackground(.hidden)
            .font(.body)
            .padding()
            .padding(.top, headerHeight)
            .accessibilityLabel("Scratchpad")
        case .document:
            FieldNotes(text: Binding(
                get: { library.notes[pane.id] ?? FieldNotes.draft },
                set: { library.notes[pane.id] = $0 }
            ))
            .contentMargins(.top, headerHeight, for: .scrollContent)
            .modifier(SampleScrollEdge(height: headerHeight))
        case .images:
            PhotoCarousel(selection: Binding(
                get: { library.selections[pane.id] ?? 0 },
                set: { library.selections[pane.id] = $0 }
            ))
        case .web:
            MissionGuideView()
                .modifier(SampleScrollEdge(height: headerHeight))
        }
    }
}

private struct FieldNotes: View {
    @Binding var text: String

    static let draft = """
    The first thing I notice is how little of the frame the Earth takes up. A blue crescent, barely wider than my thumb, hangs above a horizon the color of ash.

    The foreground is all texture. Each crater holds a pocket of shadow. Above it, the black sky gives the eye no sense of distance.

    For the print, keep the horizon low and leave the empty sky intact. Try the far side photograph on the facing page.

    In the second frame, look for the curve of the Earth. The clouds reach almost to the edge of the disc.

    Try a tighter crop for the final plate. Leave enough room above the horizon to see where the shadows end.
    """

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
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
            .padding(.horizontal, 26)
            .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.always)
    }
}

private struct SampleScrollEdge: ViewModifier {
    let height: CGFloat

    func body(content: Content) -> some View {
        // The kit's header lays a gradient-faded material over the content,
        // so the content itself stays opaque and scrolls under the blur.
        content
            .scrollEdgeEffectStyle(.soft, for: .top)
    }
}

#Preview {
    @Previewable @State var selection: SampleLibrary = .init()
    let pane: SamplePane = .init(library: selection, pane: .init(title: "Testing"))

    SamplePane(library: pane.library, pane: pane.pane)
        .enableInjection()
}

private struct MissionGuideView: View {
    var body: some View {
        if let url = Bundle.main.url(forResource: "mission", withExtension: "html") {
            WebView(url: url)
                // Sample the band the pane header floats over; the width is
                // clamped to the viewport at sampling time.
                .autoSampleBackgroundScheme(detectionRect: CGRect(
                    x: 0,
                    y: 0,
                    width: .greatestFiniteMagnitude,
                    height: PaneTheme.headerHeight * 1.5
                ))
        } else {
            ContentUnavailableView("Mission guide unavailable", systemImage: "globe")
        }
    }
}
