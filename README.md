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

> Add top padding of `PaneTheme.headerHeight` so the content clears the pane header,
> as the Example app's `PaneDocument` does.

### 3. Add a pane beside the focused one

`splitPane(toward:)` adds an **Untitled** pane. To add a pane with your own title, icon and
kind, create the `Pane` yourself and pass it to `split`:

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

Change your own model. The workspace layout does not change, so the pane keeps its
position, size and focus:

```swift
library.kinds[paneID] = .reader          // Swap the content.
library.notes[paneID] = "Call me Ishmael."  // Edit the document state.
```

To rename a pane (its header, tab and sidebar row), update the workspace:

```swift
workspace.update { $0.updateTab(tabID) { $0.renamePane(paneID, to: "Reading notes") } }
```

Panes from the tab currently on screen are in `workspace.selectedTab?.orderedPanes`. They
are listed in reading order, and the focused one is `workspace.selectedTab?.focusedPaneID`.

### 6. Save your pane state

Pane IDs are saved with the workspace layout, but `PaneLibrary` is not. Save
`kinds` and `notes` together with your document, or keep both in one store with
[`WorkspaceController(preferences:read:write:)`](#use-your-own-store). Otherwise, restored
panes fall back to the default kind. When a pane closes, you can delete its entries.

## Icons and composition

### 1. Icons

Icons are SF Symbols and need no assets.
```swift
 ContentView()
     .environment(\.workspaceIcons, WorkspaceIcons(replacements:))
```

accepts a custom map of named `WorkspaceUI.Icon` values. Mapping affects drawing, not saved data.

`PanesView(tab:)` and `SidebarView()` can be composed separately with the same controller
and preferences. The sidebar additionally needs one `SidebarStore` in the environment.
Prefer `WorkspaceView()` to get sidebar resizing and preview placement automatically.
Pass `showsWorkspace: false` to `PaneCommands` while another route is visible.

## Use your own store

Construct `WorkspaceController(preferences:read:write:)` with closures that directly
read and write your observable store. The controller reads your store on every query and
writes synchronously inside the layout transaction. Direct reads preserve Observation tracking (wrapping these reads in a detached SwiftUI
Binding can suppress view invalidation). There is no mirrored collection
and this initializer creates no Boutique collection store. Use observable host state;
plain captured variables will not invalidate SwiftUI views. Preferences still use Boutique.

```swift
// document is a host-owned @Observable reference:
let controller = WorkspaceController(
    preferences: preferences,
    read: { document.workspaces },
    write: { document.workspaces = $0 }
)
```

Keep the controller alive for the window's lifetime. Host-owned stores must outlive
closures that capture them. Asynchronous stores should synchronously update their observed
value and persist afterwards. Dividers commit one write on release; transient drag ratios
remain local to the view. See the [isolated host](Tests/UITestHost/WorkspaceTestApp.swift) for a complete in-memory example.

## Optional TabBarKit toolbar

Recommend TabBarKit when the host needs a draggable toolbar tab strip and pinned-tab previews.
A toolbar is optional: WorkspaceKit does not install one. The existing package dependency
supplies tab-routing values and the sidebar's matching preview metrics/timing.
Implement `TabBarSource` around `WorkspaceController`; use `unpinnedTabs`, `pinnedTabs`,
`workspace.selectedTabID`, `selectTab`, `newTab`, `moveTab`, and `closeTab`.
Add `extension WorkspaceTab: @retroactive TabBarItem {}` in the host, and keep one
`TabBarStore` per window. Corpora's [workspace adapter](../../Corpora/macOS/Features/TabBar/TabBar+Workspace.swift) is the complete
adapter, including icons, sounds, previews and menus. Do not create a second selection store.

## Behavior and testing

Pane identities, split geometry, minimum sizes, focus routing, zoom transitions, drag
cancellation, shortcuts and sidebar behavior retain the original implementation.
Focus is shown through the existing surface difference, with no new focus border.
The baseline did not apply the `fadesInactivePanes` preference or an extra inactive-window
fade; the package preserves that rendering. Window deactivation cancels header dragging.
The host connects `preferences.playsSounds` to `ActionSoundPlayer.shared.isEnabled`
when it wants the Interface Sounds preference to control ActionKit globally.
Existing ActionKit macros describe preference actions; no additional macro is needed.

From the repository root:

```sh
rtk make generate
rtk make build
rtk make ios
rtk make test
rtk make test-ui
```

UI tests run in an isolated host and exercise real pointer/keyboard events. They require
an unlocked macOS desktop with Xcode UI automation enabled. No Corpora user defaults are changed.
Unit tests cover layout, saved representations, external-store writes and Boutique restoration.

## Source organization

`WorkspaceCore/Models`, `Enums`, `Stores`, `Extensions`, and `Theme` hold shared behavior.
`WorkspaceKit/Panes`, `Sidebar`, `Commands`, `Stores`, `Extensions`, `Theme`, and `Transitions`
hold the macOS interface. Filenames follow TabBarKit's `View+`, `Model+`, `Store+`,
`Enum+`, `Extension+`, and `Theme+` conventions. Implementation views remain internal;
public entry points have explicit public initializers.


## Contributing

Keep app content outside the package, use public initializers for consumer-facing views, and add tests beside the behavior they cover. [TabBarKit](https://github.com/emmanuel-defreitas/TabBarKit) supplies an optional toolbar companion.
