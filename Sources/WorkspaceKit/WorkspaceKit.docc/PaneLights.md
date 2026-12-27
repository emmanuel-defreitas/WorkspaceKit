# Replace a pane's lights with your own

Swap the standard minimize, zoom and close lights for controls that carry your app's actions.

## Overview

Every pane header ends in a row of window-style lights. Apply `paneControls(_:)` to the view your pane renderer returns, and the `PaneControl` lights you build replace the standard row — same spacing, same shared hover, same sounds.

![A pane header with custom lights, and the minimized bar keeping the close and zoom lights beside the restore button.](pane-lights)

```swift
WorkspaceView { pane in
    Editor(pane)
        .paneControls {
            PaneControl(action: .minimize)
            PaneControl(.accent, "Pin Pane") { pin(pane) }
            PaneControl(action: .close)
        }
}
```

A light does one of two things: it performs one of the pane's standard actions for you, or it runs a closure of your own.

## Hand a light a standard action

Pass a `PaneControlAction` and the pane's header performs it — you write no controller code. The light takes the action's role, so it looks the part without configuration:

```swift
content
    .paneControls {
        PaneControl(action: .minimize)   // yellow, "Minimize Pane"
        PaneControl(action: .expand)     // green, zoom or restore
        PaneControl(action: .close)      // red, "Close Pane"
    }
```

- `close` closes the pane.
- `minimize` moves it to the floating bar at the bottom of its tab.
- `expand` zooms the pane to fill the tab, or restores the tiled layout while it's zoomed. A `resize` light reverses its arrows while the pane is zoomed, reading `\.isZoomed` and `\.canZoom` from its environment.

A light with a standard action dims while the pane can't take it — Expand on a pane alone in its tab, for example. Give it a title to change what VoiceOver and the tooltip say while keeping the action's role:

```swift
PaneControl("Fill Tab", action: .expand)
```

## Keep a role, inherit its behavior

A light that keeps a role inherits that role's behavior, whatever its color. The zoom role carries the most: clicking expands the pane or shrinks it while zoomed, and dwelling on the light opens the standard green light's popover — the pane's Split and Arrange options — after the same delay:

```swift
content
    .paneControls {
        PaneControl(.accent, action: .expand)   // accent-colored, full zoom behavior
        PaneControl(.resize()) { zoomLog(pane) } // your action on click, popover on dwell
    }
```

- A light with the standard `expand` action is in the zoom role even under a custom color such as `.accent`. One with a closure of its own joins it by taking the `resize` role.
- The popover's options come from `\.paneWindowOptions`, which the pane's header fills with the same splits and arrangements the standard lights offer. Outside a pane's header the value is `nil` and the popover stays closed.
- While the pane is zoomed there is nothing to split or arrange, so the light acts as Shrink alone. In the minimized bar the popover stays closed, as with the standard lights.
- An `expand` light over a pane that can't zoom — one alone in its tab — stays live while it has options to offer, and clicking it opens them, like the standard light's "Pane Options".

## Run your own action

Pass a closure and pick a role for the light's color and glyph — `close`, `minimize`, `resize`, the app's `accent` color, or `none` for a plain gray light:

```swift
content
    .paneControls {
        PaneControl(.accent, "Pin Pane", icon: .symbol(.pin)) { pin(pane) }
        PaneControl(.close, "Discard") { discard(pane) }
    }
```

The controls render in the header, not in your content, so they read the header's environment. Capture whatever the actions need in their closures.

By default a light sits gray and takes its color on hover, like the standard lights. Pass `highlight: .always` for a permanently colored light. An explicit `icon:` stands in for the role's glyph; a light without a title is named after its role, such as "Close Pane".

## Follow the pane into the minimized bar

When the pane is minimized, its lights move into the floating bar beside its restore button — but the bar keeps only the lights that close or zoom the pane, so a stashed pane can still be dismissed or brought back zoomed. The roles, titles and icons you gave in the header carry over. An Expand light in the bar restores the pane zoomed.

A light can check where it's rendered through `\.paneControlPlacement`, which is `header` in the pane's header and `minimizedBar` in the floating bar.

## Build a standalone light row

Outside a workspace, the same pieces work on their own. `PaneControl` performs standard actions through a `PaneControlActionHandler` in the environment; install one to route the actions yourself, and group lights so they share hover feedback:

```swift
HStack(spacing: PaneControlTheme.spacing) {
    PaneControl(action: .minimize)
    PaneControl(action: .close)
}
.panelControlGroup()
.environment(\.paneControlActionHandler,
             PaneControlActionHandler(id: pane.id) { action in
                 switch action {
                 case .close: controller.closePane(pane.id)
                 case .minimize: controller.minimizePane(pane.id)
                 case .expand: controller.toggleZoom(pane.id)
                 }
             })
```

Handlers with the same `id` compare equal, so SwiftUI leaves the lights alone across header updates instead of rebuilding them each time.

## See Also

- <doc:PaneInteractions>
