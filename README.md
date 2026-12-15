<p align="center">
  <img src="Documentation/Media/logo.png" width="128" height="128" alt="WorkspaceKit package icon">
</p>
<h1 align="center">WorkspaceKit</h1>
<p align="center">Give every document room to work.</p>
<p align="center"><strong>Swift 6.3+ · macOS 26+ · SwiftUI · Boutique</strong></p>

[![CI](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml/badge.svg)](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml)

![WorkspaceKit with a split layout in a standalone native host](Documentation/Media/screenshot.png)

[Quick start](#quick-start) · [Your content](#3-provide-pane-content) · [Custom storage](#use-your-own-store) · [Demo](#see-it-in-motion)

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
Requires Swift 6.3+ and macOS 26.
Link `WorkspaceKit` and `WorkspaceCore` to a Mac app; link only `WorkspaceCore` to iOS 26.
The package imports no app module. Xcode resolves Boutique, SwifterSwift, Specular, ViewCondition, TabBarKit, Swift Syntax, Jiggicons and SFSymbols. ActionKit and CorporaUI are included as targets in this package so the released package has no local-package dependencies.

| Product | Platform | Responsibility |
| --- | --- | --- |
| `WorkspaceKit` | macOS 26+ | Panes, sidebar, dividers, previews and commands |
| `WorkspaceCore` | macOS / iOS 26+ | Models, controller, preferences and persistence |

In a package manifest, add `.package(path: "../WorkspaceKit")` and link:

```swift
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
    @State private var workspace: WorkspaceController

    init() {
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

The default controller stores `workspace.collection` with Boutique. Preference keys
remain `workspace.preferences.*`. Pass a dedicated `UserDefaults` suite to **both**
initializers for previews/tests. Existing serialized field names and icon encoding are unchanged.
Import Boutique when using `$motion.set`, `$headerVisibility.binding`, or other stored values.

### 3. Provide pane content

Create one renderer and install it on the workspace:

```swift
let content = WorkspacePaneContent { pane in
    Text("Document: \(pane.title)") // Replace with your document view.
}

WorkspaceView()
    .environment(workspace)
    .environment(preferences)
    .environment(content)
```
 The same renderer supplies the live pane
and sidebar miniature. Host document state stays outside the package and should be keyed
by the stable pane ID. Without a renderer, the original icon/title placeholder appears.

### 4. Try the workspace

Open **Panes → Split Right**, drag the divider to resize, then double-click it to balance. Click a pane to focus it and press **Shift–Command–Return** to zoom and restore it. Drag a pane header to rearrange the layout.

## Icons and composition

SF Symbols are the default and need no assets. Set
`.environment(\.workspaceIcons, .original)` to retain Corpora's Jiggicons appearance;
register the drawings in your app and set `Icon.drawings` to their bundle, as Corpora does.
Licensed icon files are not distributed in this package. `WorkspaceIcons(replacements:)`
accepts a custom map of named `CorporaUI.Icon` values. Mapping affects drawing, not saved data.
Corpora explicitly selects the original artwork, preserving its existing visuals.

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
