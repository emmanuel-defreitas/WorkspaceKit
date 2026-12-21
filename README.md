<p align="center">
  <img src="Documentation/Media/logo.png" width="128" height="128" alt="WorkspaceKit package icon">
</p>
<h1 align="center">WorkspaceKit</h1>
<p align="center">Give every document room to work.</p>
<p align="center"><strong>Swift 6.3+ · macOS 26+ · SwiftUI · Boutique</strong></p>

[![CI](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml/badge.svg)](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml)

![WorkspaceKit with a split layout in a standalone native host](Documentation/Media/screenshot.png)

- [Quick start](#quick-start)
- [Your content](#3-provide-pane-content)
- [Add panes and change their content](#add-panes-and-change-their-content)
- [Custom store](#use-your-own-store)

Tiled macOS workspaces extracted from Corpora: panes, split dividers, header dragging,
focus, zoom, sidebar navigation, pinned tabs, previews, and the Panes menu.

## See it in motion

![Splitting, focusing and zooming panes](Documentation/Media/demo.gif)

[Watch the short video demo](Documentation/Media/demo.mp4). The native Reading Room demo places a book, editable notes and chapter navigation inside real workspace panes.

## Run the demo app

From the repository root:

```sh
rtk bash Examples/PackageDemos/build.sh
```

Open `Examples/PackageDemos/.build/PackageDemos.app`, then select the demo from its **Window** menu. See the [demo guide and source](../../Examples/PackageDemos/README.md). All documents are sample data kept in memory.

## Quick start

### 1. Add the package

Add `WorkspaceKit` from `https://github.com/emmanuel-defreitas/WorkspaceKit.git` as a Swift package.
>Requires Swift 6.3+ and macOS 26.

- Link `WorkspaceKit` and `WorkspaceCore` to a Mac app; link only `WorkspaceCore` to iOS 26.
- The package imports no app module. Xcode resolves Boutique, SwifterSwift, ViewCondition, TabBarKit, Inject, Swift Syntax and SFSymbols. 
- ActionKit and WorkspaceUI are included as targets in this package so the released package has no local-package dependencies.

| Product | Platform | Responsibility |
| --- | --- | --- |
| `WorkspaceKit` | macOS 26+ | Panes, sidebar, dividers, previews and commands |
| `WorkspaceCore` | macOS / iOS 26+ | Models, controller, preferences and persistence |

In a package manifest, add `.package(url: "https://github.com/emmanuel-defreitas/WorkspaceKit.git")` and link:

```swift
.package(url: "https://github.com/emmanuel-defreitas/WorkspaceKit.git", from: "main")
// ...other dependencies
.product(name: "WorkspaceKit", package: "WorkspaceKit"),
.product(name: "WorkspaceCore", package: "WorkspaceKit")
```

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
            WorkspaceView()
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
- Pass a dedicated `UserDefaults` suite to **both** initializers for previews/tests. Existing serialized field names and icon encoding are unchanged.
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


### 4. Or: plug-and-play pane kinds

Register each kind once, then open panes by name. Panes opened this way remember their
kind across launches, and the sidebar follows:

```swift
// After WorkspaceController(preferences:storage:):
let registry = PaneKindRegistry()
workspace.paneKindRegistry = registry

registry.register(PaneKind(rawValue: "reader")) { context in
    ReaderView(pane: context.pane)          // `context.controller` acts on the pane.
}
registry.register(PaneKind(rawValue: "notes"), constrain: workspace.id) { context in
    NotesView(paneID: context.pane.id)      // Only this workspace allows the kind.
}

workspace.openPane(of: PaneKind(rawValue: "reader"), title: "Moby-Dick",
                   icon: .symbol(.bookPages))                  // Split beside focus.
workspace.newTab(kind: PaneKind(rawValue: "notes"))            // A tab of one pane.
```

The untitled kind stays first; panes opened by other means show the workspace's
`defaultPaneKind`. The registry is `@Observable`, so pane menus and the sidebar see
every kind the workspace allows. A kind's saved kind comes back after a relaunch.

#### Skip the boilerplate with macros

`@Paneable` and `@Workspace` (import `WorkspaceKitMacros`) expand to the registration
and install calls above:

```swift
import WorkspaceKitMacros   // macros only; WorkspaceKit declares them.

@Paneable
struct FileExplorer: View {
    @Environment(\.paneContext) private var paneContext: PaneContext?
    var body: some View { Text("Explorer") }
}

@Workspace(title: "File Explorer")
struct ExplorerWorkspace { }

// Setup once:
FileExplorer.register(in: registry)
workspace.updateCollection { ExplorerWorkspace.install(in: &$0) }
workspace.selectWorkspace(ExplorerWorkspace.workspaceID)
```

The workspace's identifier is fixed from the type name at compile time, so its saved
layout and selection survive relaunches.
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

enum PaneKind: String, Codable {
    case notes, reader, inspector
}

/// Host-owned state, keyed by the stable pane ID.
@Observable
final class PaneLibrary {
    var kinds: [Pane.ID: PaneKind] = [:]
    var notes: [Pane.ID: String] = [:]

    /// Panes from **Panes → Split Right** and **New Tab** have no kind yet.
    func kind(of pane: Pane) -> PaneKind { kinds[pane.id] ?? .notes }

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
> See `Examples/Example/Sources/WorkspaceExample.swift` → `PaneDocument` for the full pattern.

### 3. Add a pane beside the focused one

- `splitPane(toward:)` adds an **Untitled** pane.
- For your own title, icon and kind, create the `Pane` and pass it to `split`:

```swift
extension WorkspaceController {
    func openPane(
        _ kind: PaneKind,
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
        .closePane: .symbol(.minusCircle),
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
| `WorkspaceView()` | anything above auto-included | recommended; handles resizing + preview placement |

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

See the [isolated host](Tests/UITestHost/WorkspaceTestApp.swift) for a complete
in-memory example.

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
4. See [TabBar+Workspace.swift](../../Corpora/macOS/Features/TabBar/TabBar+Workspace.swift)
   for the complete adapter (icons, sounds, previews, menus).

## Behavior and testing

- Pane identities, split geometry, minimum sizes, focus routing, zoom transitions, drag
  cancellation, shortcuts and sidebar behavior retain the original implementation.
- Focus shows through the existing surface difference — no new focus border.
- `fadesInactivePanes` stays a visual no-op, matching the baseline.
- Window deactivation cancels header dragging.
- Host opt-in: connect `preferences.playsSounds` to `ActionSoundPlayer.shared.isEnabled`
  when the Interface Sounds preference should control ActionKit globally.
- ActionKit macros already describe preference actions; nothing extra to add.

From the repository root:

| Command | Does |
|---|---|
| `rtk make generate` | regenerate plugin sources |
| `rtk make build` | Swift package build |
| `rtk make ios` | iOS 26 platform build |
| `rtk make test` | unit tests (layout, saved representations, external-store writes, Boutique restoration) |
| `rtk make test-ui` | real pointer/keyboard tests — needs an unlocked macOS desktop with Xcode UI automation; touches no Corpora defaults |

## Source organization

| Module | Folders | Role |
|---|---|---|
| `WorkspaceCore` | `Models`, `Enums`, `Stores`, `Extensions`, `Theme` | shared behavior |
| `WorkspaceKit` | `Panes`, `Sidebar`, `Commands`, `Stores`, `Extensions`, `Theme`, `Transitions` | macOS interface |

- Filenames follow TabBarKit's suffix convention: `View+`, `Model+`, `Store+`, `Enum+`,
  `Extension+`, `Theme+`.
- Implementation views stay internal; consumer-facing types expose explicit
  `public init`.


## Contributing

- Keep app content outside the package.
- Consumer-facing views use explicit `public init`.
- Add tests beside the behavior they cover.

[TabBarKit](https://github.com/emmanuel-defreitas/TabBarKit) is the optional toolbar companion.
