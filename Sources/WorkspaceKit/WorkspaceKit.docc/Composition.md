# Compose the sidebar, panes and menus

Choose the built-in window layout or embed individual pieces in a custom route.

## Lay out a custom route

``WorkspaceView`` manages the resizable sidebar, its quick preview overlay, and the selected tab. If a route needs different chrome, compose the views with your own sizing and preview policy.

```swift
import SwiftUI
import WorkspaceCore
import WorkspaceKit

struct ReadingRoute: View {
    @Environment(WorkspaceController.self) private var controller
    @State private var sidebar = SidebarStore()

    var body: some View {
        HStack(spacing: 8) {
            SidebarView()
                .environment(sidebar)
                .frame(width: 240)
            if let tab = controller.selectedTab {
                PanesView(tab: tab).id(tab.id)
            }
        }
        .paneContent { pane in Label(pane: pane) }
    }
}
```

Supply the same controller and preferences as <doc:FirstWindow>. Change the tab identity at the view boundary to discard transient drag state on tab switches. Set a flexible minimum on large documents and let them scroll rather than forcing adjacent headers out of their panes.

## Choose components

| Component | Use |
| --- | --- |
| ``SidebarView`` | Display the General and Tabs sections, pinned tabs and pane rows. Supply a SidebarStore for hover and renaming. |
| ``PanesView`` | Render the selected tab with dividers, focus, zoom and header gestures. |
| ``PaneSurfaceView`` | Draw one clipped surface using the current preferences, a focus flag and an `@Namespace` value. Supply your own content and overlay. |
| ``PaneContentView`` | Resolve explicit content first, then a registered renderer, then an icon and title when neither resolves. |
| ``PaneIconView`` | Draw a pane glyph at a chosen side length. `Label(pane:)` pairs an icon with a title. |
| ``TabMenu`` | Attach tab operations in a context menu. Supply `onRename` to start the host’s editing flow. |

## Apply SwiftUI modifiers

| API | Placement |
| --- | --- |
| `.paneContent { pane in … }` | Put the closure on an ancestor of a standalone pane tree. |
| `.paneContent(library) { library, pane in … }` | Share an observable document library with the same tree. Initializer content on WorkspaceView takes precedence. |
| `.shortcut(.splitRight)` | Install a WorkspaceAction shortcut on a custom command. Give a shortcut one owner per active route. |
| `.ignoresSafeArea(.toolbar)` | Extend the workspace into the title bar and capture the window metrics for header placement. |
| `.paneDragPreventsWindowMovement(false)` | Opt out of title hover protection when the host handles movement. |
| `.paneTitle()` or `.paneTitle("Earthrise")` | Apply to a pane's content to adapt its header to the backdrop and optionally override its displayed title. |
| `.environment(\.workspaceIcons, …)` | Replace named symbols in views that resolve the workspace palette. |

```swift
.environment(\.workspaceIcons, WorkspaceIcons(replacements: [
    .splitRight: .splitColumns
]))
```

The palette changes presentation without rewriting persisted pane icons. Use ``WorkspaceIcons/system`` to restore the standard mapping. For a custom tab strip, adapt the controller's pinned and unpinned lists and selected tab ID to TabBarKit. Route selections, moves and closes back through the same controller. The host installs the toolbar.

The built-in header owns its controls. For a separately composed header, see the WorkspaceUI guide to pane controls, popover options and slots.
