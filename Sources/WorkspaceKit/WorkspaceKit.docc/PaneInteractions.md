# Split, focus, move and resize panes

Use the same controller intents for keyboard commands, header controls, context menus, and custom buttons.

## Work with a split

A tab holds up to five panes. `canSplit(_:toward:)` also checks available space, child minimums, gaps, and autobalancing once ``PanesView`` reports its size. Ask immediately before the mutation. The newly created pane receives focus.

```swift
if controller.canSplit(toward: .right) {
    controller.splitPane(toward: .right)
    controller.splitPane(toward: .bottom)
}
```

Drag a divider to pin a ratio. Only the final value is saved. Double-click the divider to balance its subtree, or call `balancePanes()` to rebalance the whole layout including pinned splits. Divider accessibility actions adjust the split in five percentage point steps.

## Minimize and restore a pane

Click the yellow minus in a pane header or choose **Minimize Pane** from its context menu. Its neighbor fills the gap. Click the pane's name in the floating bar at the bottom of the tab or in the sidebar to restore it and give it focus.

Use `controller.minimizePane(pane.id)` and `controller.showPane(pane.id, inTab: tab.id)` for custom controls. Each tab keeps at least one pane visible. Minimized panes still count toward the five-pane limit. Use `tab.visibleLayout` for the current tiles and `tab.layout` for the complete split tree.

The floating bar shows each minimized pane's close and zoom lights beside its restore button, so a stashed pane can be dismissed or brought back zoomed without restoring it first. A pane that replaced its lights with `.paneControls` keeps its own in the bar; see <doc:PaneLights>.

## Overlay a title on a photo

Every header reads the pixels behind it as the content moves, whatever the pane shows and whichever appearance the app is in. Over dark content its blur turns dark and its icon, title and description turn white; over light content the blur turns light and they turn black. Let photos and web pages extend beneath the header, and apply `.scrollEdgeEffectStyle(.pane)` to a scroll view whose content should start below it.

```swift
WorkspaceView { pane in
    Image(pane.title)
        .resizable()
        .scaledToFill()
        .paneTitle()
}
```

Use `.paneTitle("Earthrise")` to change the displayed header and its accessibility label while keeping the saved pane name in the sidebar and tabs. Omit the modifier to keep the standard header.

## Drag by the title

The lifted pane follows the pointer at two-thirds size. Hit testing uses the layout with the original space closed. Previewing a target projects a copy of the tab so the landing area accounts for pinned dividers and autobalancing.

| Pointer location | On release |
| --- | --- |
| Near an edge | Insert on that side of the target |
| Near the center | Exchange the two panes in their existing slots |
| Above the pane area | Move the pane into a new tab |
| Outside any valid target | Keep the original layout |

Press Escape to cancel. Window deactivation also cancels the gesture. Zoomed panes must be restored before rearranging them. For a direct move, use `controller.movePane(sourceID, onto: targetID, zone: .edge(.bottom))` or `.swap`. Keep host content keyed by pane ID across the move.

## Navigate by keyboard

Install ``PaneCommands`` on the scene. These are the default macOS bindings.

| Intent | Shortcut |
| --- | --- |
| Split right / down | ⌘D / ⇧⌘D |
| Split left / up | ⌃⌥⌘← / ⌃⌥⌘↑ |
| Focus a neighbor | ⌥⌘ and an arrow key |
| Previous / next in reading order | ⌘[ / ⌘] |
| Zoom / restore | ⇧⌘Return |
| Balance panes | ⌃⌘= |
| Move to new tab | ⌥⌘T |
| Close pane | ⌥⌘W |
| Toggle autobalancing / focus follows pointer / fade preference | ⌃⌘B / ⌃⌘P / ⌃⌘I |

Clicking content focuses a pane. With focus follows pointer enabled, simply entering a pane changes focus. Spread two fingers to zoom and pinch to restore. The other panes stay mounted while hidden. Closing the last pane closes its tab. The workspace maintains a replacement when needed.

## Keep the window still

The default title guard temporarily disables movement of the containing window when a draggable title overlaps the title bar. An active drag retains the guard as the pointer leaves. An originally immovable window stays immovable. Apply `.paneDragPreventsWindowMovement(false)` to the workspace when a host already manages this interaction.

For an edge-to-edge title bar, use `.ignoresSafeArea(.toolbar)` on ``WorkspaceView`` and a hidden-title-bar scene. Reserve `PaneTheme.headerHeight` above controls that the header would cover. For other safe areas use SwiftUI’s explicit `edges:` overload.

```swift
WindowGroup {
    WorkspaceView { pane in content(for: pane) }
        .ignoresSafeArea(.toolbar)
}
.windowStyle(.hiddenTitleBar)
```

The modifier measures the window for you and publishes the results through the environment: `\.titlebarHeight` is the height of the region the content extends into, and `\.trafficLightsTrailingX` is where the window controls end, so leading controls can clear them. Views can read `\.ignoresSafeArea` to notice they're rendering edge to edge.
