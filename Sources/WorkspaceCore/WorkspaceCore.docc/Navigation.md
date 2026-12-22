# Route tabs, panes and workspaces

Use stable IDs to address off-screen content and reading order for keyboard navigation.

## Navigate within a tab

``WorkspaceTab/panes`` is the flat content list. Use `orderedPanes` for screen order and `leadPane` for the leading item. A custom tab title wins over the focused title. `summary` supplies a short description. Select a pane directly with `focusPane`, move toward a geometric neighbor with `moveFocus(toward:)`, or step through the order with `focusAdjacentPane(step:)`. A step of -1 goes backward.

```swift
if let place = controller.focusedPlace {
    controller.renamePane(at: place, to: "Observation log")
    controller.showPane(at: place)
}
```

``PanePlace`` carries the workspace, tab and pane IDs together. Resolve a saved place with `pane(at:)` before using it. `showPane(at:)` selects its parents. `closePane(at:)` can address a background tab. The overloads of `showPane(_:inTab:)` support callers that already have IDs.

## Manage tabs

| Operation | Controller calls and behavior |
| --- | --- |
| Create | `newTab()` opens an untouched tab. Selecting another tab can discard it until the user edits, pins or deliberately focuses it. `newTab(kind:)` opens registered content. |
| Select | Use `selectTab(_:)`, a zero-based `selectTab(at:)` or wrapping `selectAdjacentTab(step:)`. |
| Organize | `renameTab(_:to:)` sets its label. `moveTab(_:toIndex:)` reorders among all tabs. `toggleCollapsed(_:of:)` folds a sidebar group. |
| Pin | Check `canTogglePinned`. Up to three pinned tabs precede the unpinned ones. `openPinnedTabs()` selects a single pinned tab or expands the pinned list when there are several. |
| Close | `closeTab()` targets the selected tab. `closeOtherTabs(keeping:)` retains a named tab. Closing the final tab creates a replacement. |

Use `toggleSidebar()` and `toggleInspector()` from host controls. ``SidebarStore`` tracks editing IDs and the hovered row frame. End editing before replacing the row being edited.

## Move across boundaries

`movePaneToNewTab()` detaches a pane from a multi-pane tab. `moveTab(_:toWorkspace:)` sends a tab to an existing workspace in the background. `moveTabToNewWorkspace(_:)` creates and selects a workspace for the moved tab. Use `newWorkspace()`, `selectWorkspace(_:)` and `closeWorkspace(_:)` for the outer collection.

To install an app-defined workspace, save a stable ID and seed its first tab. A second install with the same ID leaves the existing layout and selection alone.

```swift
controller.updateCollection { collection in
    collection.install(id: projectID, name: "Observatory") {
        $0.addTab(isUntouched: false)
    }
}
controller.selectWorkspace(projectID)
```

Use `Workspace.starter(name:)` for a ready-to-use value. `Workspace.named(id:name:)` begins empty so a custom installer can seed it. Use `receive` for an existing workspace, or `takeTab` and `receiveTab` when coordinating your own transfer. Prefer controller operations for normal UI actions.
