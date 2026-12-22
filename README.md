<p align="center">
  <img src="assets/logo.png" width="128" height="128" alt="WorkspaceKit package icon">
</p>
<h1 align="center">WorkspaceKit</h1>
<p align="center">Give every document room to work.</p>
<p align="center"><strong>Swift 6.3+ · macOS 26+ · SwiftUI · Boutique</strong></p>

[![CI](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml/badge.svg)](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml)

[**Browse the DocC guides and API reference**](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/) · [Quick start](#quick-start) · [Run the demo](#run-the-demo-app) · [Custom store](#use-your-own-store)

![Lunar Atlas with editable field notes, an image viewer and an offline web page](assets/screenshot.png)

Use WorkspaceKit to tile SwiftUI documents, web views and tools in a macOS window. Your app owns document state. The package handles focus, live layout previews, resizing, zoom, sidebar navigation and pinned tabs.

## See it in motion

**Drag a header.** The other panes resize to preview the drop. Release near an edge to insert, or in the middle to swap.

![Resize the photograph and move the mission guide below the notes](assets/drag.gif)

| Page through photos and zoom with ⇧⌘Return | Split down with ⇧⌘D and write a note |
| --- | --- |
| ![The contact sheet moves from Earthrise to Earth and the lunar far side, then returns to the split layout](assets/panes.gif) | ![A scratchpad opens below the photograph](assets/split.gif) |

[Watch all three videos in DocC](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/lunaratlas/)

## Run the demo app

1. Install [Tuist](https://tuist.dev) and Xcode with a SwiftSyntax 604-compatible toolchain.
2. From the repository root, run the commands below.
3. Select **Example** on **My Mac** and press **⌘R**.

```sh
cd Examples/Example
tuist generate
```

[Lunar Atlas](Examples/Example/README.md) opens three sample panes. Edit the journal, browse NASA photographs and follow links in the bundled WebKit page. **Samples** opens another copy. The app starts fresh each launch.

## Quick start

### 1. Add the package

In Xcode, add `https://github.com/emmanuel-defreitas/WorkspaceKit.git`. Select version 0.2.0 or later in the 0.2 series. For a local SwiftPM consumer, add `.package(path: "../WorkspaceKit")` under package dependencies and link these products in the app target.

```swift
.product(name: "WorkspaceKit", package: "WorkspaceKit"),
.product(name: "WorkspaceCore", package: "WorkspaceKit")
```

| Product | Use it for |
| --- | --- |
| [WorkspaceKit](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/) | macOS panes, sidebar, drag previews, commands and registration macros |
| [WorkspaceCore](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacecore/) | Models, controller, layout measurements, preferences and persistence |
| [WorkspaceUI](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspaceui/) | Standalone controls, icons, popovers and conversation views |
| [ActionKit](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/actionkit/) | Action descriptors, toggle macros, shortcuts and sounds |

**Upgrading from 0.1.x**

1. Replace the `CorporaUI` product and import with `WorkspaceUI` if your app uses it directly.
2. Replace `Icon.jiggicon(...)` with `Icon.symbol(...)`. Use `icon.name` for the SF Symbol name.
3. Check saved icons. The decoder reads older `sf:` names and uses the menu symbol from older drawn icons when available. Map any remaining custom IDs to valid SF Symbols. New saves store the symbol name without a prefix.

### 2. Create a window

```swift
import SwiftUI
import WorkspaceCore
import WorkspaceKit

@main
struct NotesApp: App {
    @State private var preferences: WorkspacePreferences
    // The default controller stores `workspace.collection` with Boutique.
    @State private var workspace: WorkspaceController

    init() {
        //  Preference keys remain `workspace.preferences.*`.
        let preferences = WorkspacePreferences()
        _preferences = State(initialValue: preferences)
        _workspace = State(initialValue: WorkspaceController(preferences: preferences))
    }

    var body: some Scene {
        WindowGroup {
            WorkspaceView { pane in Text(pane.title) }
                .environment(workspace)
                .environment(preferences)
                .frame(minWidth: 800, minHeight: 500)
        }
        .commands {
            PaneCommands(controller: workspace, preferences: preferences)
        }
    }
}
```

**Important**
- Pass a dedicated `UserDefaults` suite to **both** initializers for previews/tests.
- Import Boutique when using `$motion.set`, `$headerVisibility.binding`, or other stored values.

### 3. Provide pane content

Hand the workspace a content renderer, or register pane kinds (below). The renderer
keys document state by the stable pane ID:

```swift
WorkspaceView(paneContent: { pane in
    Text("Document: \(pane.title)") // Replace with your document view.
})
.environment(workspace)
.environment(preferences)
```

> The same renderer supplies the live pane and the sidebar miniature. Host document state
> stays outside the package and should be keyed by the stable pane ID. Without content,
> the original icon and title placeholder appears.


### 4. Register reusable pane kinds

Keep a `PaneKindRegistry` alive beside the controller. The controller stores a weak reference. Import `WorkspaceKit` and `WorkspaceCore`. Both macros add static peers to the enclosing type, so use a namespace for each.

```swift
@MainActor enum Explorer {
    @Paneable struct FileExplorer: View {
        @Environment(\.paneContext) private var context
        var body: some View { Text(context?.pane.title ?? "Files") }
    }
}

@MainActor enum Library {
    @Workspace(title: "Library", panes: [PaneKind(rawValue: "file_explorer")])
    struct ReadingRoom {}
}
```

```swift
workspace.updateCollection { Library.install(in: &$0) }
workspace.selectWorkspace(Library.workspaceID)
workspace.paneKindRegistry = registry
Explorer.register(in: registry, constrain: Library.workspaceID)
workspace.openPane(of: Explorer.paneKind, title: "Files")
```

The [content and macros guide](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/contentandmacros/) shows how to resolve the registered renderer in `WorkspaceView` and handle unregistered panes.

### 5. Try the workspace

Open **Panes → Split Right**, drag the divider to resize, then double-click it to balance. Click a pane to focus it and press **Shift–Command–Return** to zoom and restore it. Drag a pane header to rearrange the layout.

## Add panes and change their content

A `Pane` holds only a title, an optional description, and an optional icon. Its layout
position is stored in the tab, and your app decides what the pane shows. Keep a map from
`pane.id` to your own content model, then switch on that model in the renderer.

### 1. Describe your pane kinds

```swift
import SwiftUI
import SFSymbols      // For `.symbol(...)` icon names.
import WorkspaceCore
import WorkspaceUI    // `Icon`
import WorkspaceKit

enum DocumentKind: String, Codable {
    case notes, reader, inspector
}

/// Host-owned state, keyed by the stable pane ID.
@Observable
final class PaneLibrary {
    var kinds: [Pane.ID: DocumentKind] = [:]
    var notes: [Pane.ID: String] = [:]

    /// Panes from **Panes → Split Right** and **New Tab** have no kind yet.
    func kind(of pane: Pane) -> DocumentKind { kinds[pane.id] ?? .notes }

    func notes(for id: Pane.ID) -> Binding<String> {
        Binding(get: { self.notes[id, default: ""] }, set: { self.notes[id] = $0 })
    }
}
```

### 2. Render each kind

The renderer runs inside the pane's `body`. Because `PaneLibrary` is `@Observable`, a change
to `kinds` or `notes` redraws only the panes that read it. Sidebar previews update too.

```swift
WorkspaceView(library) { library, pane in
    switch library.kind(of: pane) {
    case .notes:
        TextEditor(text: library.notes(for: pane.id))
    case .reader:
        ReaderView(title: pane.title)        // Your views.
    case .inspector:
        InspectorView(paneID: pane.id)
    }
}
.environment(workspace)
.environment(preferences)
```

> **Header padding** — your content should add top padding so it clears the pane's header:
>
> ```swift
> .padding(.top, PaneTheme.headerHeight)
> ```
>
> See [SamplePane](Examples/Example/Sources/View+SamplePane.swift) for the full pattern.

### 3. Add a pane beside the focused one

- `splitPane(toward:)` adds an **Untitled** pane.
- For your own title, icon and kind, create the `Pane` and pass it to `split`:

```swift
extension WorkspaceController {
    func openPane(
        _ kind: DocumentKind,
        title: String,
        description: String? = nil,
        icon: Icon,
        toward edge: PaneEdge = .right,
        library: PaneLibrary
    ) {
        // Stops when the tab is full or the new pane would be too small.
        guard canSplit(toward: edge) else { return }

        let pane = Pane(title: title, description: description, icon: icon)
        library.kinds[pane.id] = kind                 // Record the content first.

        let autobalance = preferences.autobalancesSplits
        update { workspace in                         // One animated, saved change.
            guard let target = workspace.selectedTab?.focusedPaneID else { return }
            workspace.updateSelectedTab {
                $0.split(target, toward: edge, adding: pane, autobalance: autobalance)
            }
        }
    }
}

// Reader on the right, inspector below it:
workspace.openPane(.reader, title: "Moby-Dick", description: "Chapter 1", icon: .symbol(.bookPages), library: library)
workspace.openPane(.inspector, title: "Inspector", icon: .symbol(.sidebarRight),
                   toward: .bottom, library: library)
```

`split` focuses the new pane, so the second call splits the reader. Use `.left`, `.right`,
`.top` or `.bottom` to choose the side.

### 4. Open a pane in a new tab

```swift
let pane = Pane(title: "Scratch", icon: .symbol(.book))
library.kinds[pane.id] = .notes
workspace.update { $0.receiveTab(WorkspaceTab(pane: pane)) }   // Adds and selects the tab.
```

### 5. Change what a pane shows

Change your own model. The layout doesn't change, so the pane keeps its position, size
and focus:

```swift
library.kinds[paneID] = .reader              // Swap the content kind.
library.notes[paneID] = "Call me Ishmael."   // Edit the document text.

// Rename (updates the pane's header, tab and sidebar row together):
workspace.update { $0.updateTab(tabID) { $0.renamePane(paneID, to: "Reading notes") } }
```

- Reading order of the tab on screen: `workspace.selectedTab?.orderedPanes`
- The focused pane: `workspace.selectedTab?.focusedPaneID`

### 6. Save your pane state

- Pane **IDs** persist with the layout; `PaneLibrary` does not.
- Save `kinds` and `notes` with your document, or co-locate them with one store via
  **WorkspaceController(preferences:read:write:)** (below).
- A restored pane without a saved kind falls back to the workspace's default.
- Delete a pane's entries from `PaneLibrary` when that pane closes.

## Icons and composition

### Icons

SF Symbols by default — no image assets. Map named icons to your own:

```swift
ContentView()
    .environment(\.workspaceIcons, WorkspaceIcons(replacements: [
        .close: .symbol(.minusCircle),
        .splitRight: .symbol(.rectangleSplit2x1),
    ]))
```

- Mapping affects **drawing** only; saved pane data doesn't change.
- Keys are the workspace's named `Icon` values, values are `WorkspaceUI.Icon`.

### Composition

| View | Needs | Notes |
|---|---|---|
| `PanesView(tab:)` | controller + preferences | panes only, no sidebar |
| `SidebarView()` | controller + preferences + one `SidebarStore` in the environment | sidebar only |
| `WorkspaceView { pane in … }` | controller + preferences | recommended; handles resizing + preview placement |

```swift
// While another route is on screen, hide the workspace from the commands:
PaneCommands(controller: workspace, preferences: preferences, showsWorkspace: false)
```

### Drag panes under the macOS title bar

`WorkspaceView` and `PanesView` handle this automatically. Hovering the title of a
movable pane temporarily disables window movement if its header overlaps the title
bar or toolbar. The pane keeps the drag when it moves below the toolbar. Leaving
the title without dragging or ending the drag away from it restores window movement.
Windows already locked by the host stay locked.

If your app manages window dragging itself, opt out on the workspace or pane group.
The pane gesture stays enabled.

```swift
import WorkspaceKit

// Inside your SwiftUI view
PanesView(tab: tab)
    .paneDragPreventsWindowMovement(false)
```

## Use your own store

`WorkspaceController(preferences:read:write:)` reads and writes your observable store
directly:

```swift
// document is a host-owned @Observable reference:
let controller = WorkspaceController(
    preferences: preferences,
    read: { document.workspaces },
    write: { document.workspaces = $0 }
)
```

- **Reads** happen on every query; **writes** are synchronous inside the layout
  transaction.
- Direct reads preserve Observation tracking. A detached `Binding` can suppress view
  invalidation — avoid wrapping.
- No mirrored collection; this init creates no Boutique collection store. Preferences
  still use Boutique.
- Use observable host state: plain captured variables won't invalidate SwiftUI views.
- Keep the controller alive for the window's lifetime; captured stores must outlive the
  closures.
- Asynchronous stores update their observed value synchronously, then persist.
- Dividers commit one write on release; in-flight drag ratios stay local to the view.

See the [example store](Examples/Example/Sources/Model+SampleLibrary.swift) and [scene setup](Examples/Example/Sources/WorkspaceExample.swift).

## Optional TabBarKit toolbar

Use it when the host needs a draggable tab strip and pinned-tab previews. WorkspaceKit
does not install one.

1. Conform to `TabBarSource` around `WorkspaceController` and expose:
   - `unpinnedTabs`, `pinnedTabs`
   - `workspace.selectedTabID`
   - `selectTab`, `newTab`, `moveTab`, `closeTab`
2. Add retroactive conformance in the host:

   ```swift
   extension WorkspaceTab: @retroactive TabBarItem {}
   ```
3. Keep one `TabBarStore` per window — never a second selection store.
4. Route pinning and reordering back through `WorkspaceController`. See the [navigation guide](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacecore/navigation/).

## Build and verify

```sh
swift build
swift test
./scripts/build-docs.sh
```

The script compiles four DocC catalogs with warnings treated as errors and merges them into `.build/documentation/WorkspaceKit.doccarchive`. Open the archive in Xcode, or serve the archive under `/WorkspaceKit/` for a local preview of GitHub Pages. Set `DOCC_BASE_PATH` when hosting under another project name.

The `gh-pages` branch serves the contents of the archive at its root, including `.nojekyll`. Rebuild and publish the site after changing guides, APIs or videos. See [asset instructions](assets/README.md) for media exports.

## Contributing

- Keep app content outside the package.
- Consumer-facing views use explicit `public init`.
- Add tests beside the behavior they cover.

[TabBarKit](https://github.com/emmanuel-defreitas/TabBarKit) is the optional toolbar companion.
