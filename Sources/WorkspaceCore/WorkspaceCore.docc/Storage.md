# Persist a collection or bring your own store

Choose storage at the boundary of a window, then route every change through one controller.

## Use Boutique

``WorkspaceController/init(storage:)`` creates matching preferences and collection storage. For a named defaults suite, pass it to both objects so a preview cannot affect the running app.

```swift
import Foundation
import WorkspaceCore

@MainActor func makeController(in defaults: UserDefaults) -> WorkspaceController {
    let preferences = WorkspacePreferences(storage: defaults)
    return WorkspaceController(preferences: preferences, storage: defaults)
}
```

The saved collection uses `workspace.collection` and preferences use `workspace.preferences.*`. Preserve pane IDs and kind strings when migrating a host document. A collection that fails to decode can fall back to a starter workspace. Keep backups before changing your own format.

## Connect a document store

```swift
import Observation
import WorkspaceCore

@MainActor @Observable final class Project {
    var layout = WorkspaceCollection.starter()
    var text: [Pane.ID: String] = [:]

    func makeController(preferences: WorkspacePreferences) -> WorkspaceController {
        WorkspaceController(preferences: preferences,
            read: { self.layout },
            write: { self.layout = $0 })
    }
}
```

Keep the controller beside the project in the window. The closures retain the project. Storing that controller strongly on the same project would form a cycle. Read the observed property directly. Write it synchronously so the layout changes inside the animation transaction, then queue durable storage separately. This initializer leaves preferences in their own defaults suite.

Call `update` for a single workspace and `updateCollection` for a change spanning workspaces. Pick `.layout` for structural changes, `.focus` for selection or `.none` for a ratio the user already saw during a drag.

## Configure behavior

| Setting | Effect |
| --- | --- |
| `motion` | Choose snappy, natural or off. Use `animation` for matching host transitions. |
| `headerVisibility` | Always, hidden, or on hover. On hover also keeps the focused or dragged pane’s header visible. |
| `autobalancesSplits` | Rebalance eligible splits after structural changes, retaining pinned ratios. |
| `focusFollowsPointer` | Track pointer entry without treating it as a deliberate edit of an untouched tab. |
| `fadesInactivePanes` | Stores the preference. The current pane surface styles focus independently of this flag. |
| `isSidebarVisible`, `sidebarWidth`, `sidebarSection`, `isPinnedSectionCollapsed` | Retain sidebar presentation across launches. |
| `isInspectorVisible` | Stores the host inspector’s visibility. The host presents its contents. |
| `playsSounds` | Connect to `ActionSoundPlayer.shared.isEnabled` when this window should control process-wide playback. |

Use the projected Boutique value for writes, for example `preferences.$headerVisibility.set(.always)`, or its `binding` in a picker. `Binding.playing(_:)` adds a sound on changes. The Button, Menu, Label, Toggle and Picker extensions accept named workspace icons. Use `.any(_:)` or `.any(custom:)` to erase differing primitive button styles with ``AnyButtonStyle``.
