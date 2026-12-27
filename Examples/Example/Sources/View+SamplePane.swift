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
        preferences?.headerVisibility == .hidden ? 0 : PaneTheme.headerHeight
    }

    var body: some View {
        content
            .onScrollBackgroundSchemeChange { scheme in
                sampledScheme = scheme
            }

            .paneTitle(pane.title)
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
            .scrollEdgeEffectStyle(.pane)
        case .document:
            FieldNotes(text: Binding(
                get: { library.notes[pane.id] ?? FieldNotes.draft },
                set: { library.notes[pane.id] = $0 }
            ))
            .padding(.top, headerHeight)
             .scrollEdgeEffectStyle(.pane)
        case .images:
            PhotoCarousel(selection: Binding(
                get: { library.selections[pane.id] ?? 0 },
                set: { library.selections[pane.id] = $0 }
            ))
            .scrollEdgeEffectStyle(.pane)
        case .web:
            MissionGuideView()
                    .scrollEdgeEffectStyle(.pane)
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
                PhotoPlate(title: "Lunar far side", file: "AS08-17-2670")
                    // The plate's reader colors only its own caption; without
                    // this, its dark sample would bubble up and flip the pane
                    // header over the white paper.
//                    .transformPreference(DynamicBackgroundSchemePreferenceKey.self) { $0 = nil }
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.always)
        .autoSampleBackgroundScheme(detectionRect: CGRect(
            x: 0, y: 0, width: CGFloat.greatestFiniteMagnitude, height: 60
        ))
        // The journal is paper: white with black ink in both appearances, so
        // the pane header stays black on white whatever the system scheme.

      
        // Sample the band the pane header floats over: white paper up top, so
        // the header renders black on white until the dark plate scrolls under it.
     //   .autoSampleBackgroundScheme()
    }
}

#Preview {
    @Previewable @State var selection: SampleLibrary = .init()
    let pane: SamplePane = .init(library: selection, pane: .init(title: "Testing"))

    SamplePane(library: pane.library, pane: pane.pane)
        .enableInjection()
}

private struct MissionGuideView: View {

    let detectionRect = CGRect(
        x: 0,
        y: 0,
        width: .greatestFiniteMagnitude,
        height: PaneTheme.headerHeight * 1.5
    )

    var body: some View {
        if let url = Bundle.main.url(forResource: "mission", withExtension: "html") {
            // The band under the pane header starts over the page's dark hero
            // and scrolls into light article text; the reader re-samples as the
            // page scrolls, so the header flips with the content behind it.
            BackgroundSchemeReader(detectionRect: detectionRect) { _ in
                WebView(url: url)
            }
        } else {
            ContentUnavailableView("Mission guide unavailable", systemImage: "globe")
        }
    }
}
