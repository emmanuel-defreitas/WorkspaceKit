# Migrating pane dragging to SwiftUI drag and drop

An investigation of replacing WorkspaceKit's custom header-drag machinery with SwiftUI's
native drag and drop (`.draggable` / `.dropDestination`, with a `DropDelegate` where the
modifiers fall short), and the plan to get there without regressing move, split, swap or
zoom.

## What the custom implementation does today

| Piece | File | Role |
|---|---|---|
| `PaneDrag` | `WorkspaceCore/Models/Model+PaneDrag.swift` | Pane ID plus start and current pointer location in the `PaneDrag.space` named coordinate space. |
| `moveGesture` | `WorkspaceKit/Panes/View+PaneHeader.swift` | A `DragGesture(minimumDistance:coordinateSpace:)` on the header that publishes `PaneDrag`, plus an `NSEvent` local monitor so ⎋ cancels the drag, and grab pointer styles. |
| Lift rendering | `WorkspaceKit/Panes/View+Panes.swift` | The dragged pane is the live view scaled to 2/3, following the pointer with animation suppressed, above everything (`zIndex 4`). |
| `PaneDragPreview` | `WorkspaceKit/Panes/View+PaneDropPreview.swift` | Re-measures the layout with the lifted pane removed (gap closed), resolves the pointer to a target — a neighbour's edge, a centre swap zone, or "new tab" above the panes — and projects the post-drop layout so neighbours make room live. |
| `PaneDropPreview` | same file | The reserved-space outline and the "Move to New Tab" capsule. |
| `drop(in:)` | `WorkspaceKit/Panes/View+Panes.swift` | Commits through `WorkspaceController.movePane(_:onto:zone:)` / `movePaneToNewTab`, holding `droppedLayout` for one pass so the preview doesn't jump. |
| `PaneWindowDragGuard` | `WorkspaceKit/Panes/View+PaneDragGuard.swift` | AppKit view that makes the window immovable while a header that overlaps the titlebar is hovered or dragged. |

Model-level behaviour (zones, gap-closing, target resolution) is already pure and tested
(`Test+PaneDragPreview`, `PaneLayoutTests`); only the gesture plumbing is custom.

## Why move to native drag and drop

- **Cross-surface drags for free.** A `Transferable` pane payload can leave the panes
  area: onto the tab bar (move to that tab), onto another window of the same app, or in
  principle between processes. The custom gesture can never leave its coordinate space —
  today "move to tab" is a one-off zone above the panes.
- **System drag session semantics.** ⎋-to-cancel, drag re-entry, and spring-loaded
  destinations come from AppKit's session; the `NSEvent` escape monitor and the
  `@GestureState` reset bookkeeping go away.
- **Window-movement conflict shrinks.** During a native drag session the window doesn't
  move anyway; `PaneWindowDragGuard` remains only for plain *hover* over the titlebar.
- **Accessibility.** Native drag sources and destinations are exposed to accessibility
  features that a `DragGesture` is invisible to.

## What native drag and drop cannot do (the risks)

1. **The lifted pane is a snapshot, not a live view.** `.draggable` renders a flattened
   drag image. Today the lifted pane is the real view at 2/3 scale — live content, glass
   and shadow. Closest native equivalent: a custom preview via
   `contentShape(.dragPreview, …)` sized like the lift, with the source left in place and
   dimmed. The "live pane follows the pointer" feel is the main visual cost; prototype
   first (phase 0).
2. **Continuous pointer tracking moves into the destinations.** The gap-closed preview
   needs the pointer position everywhere over the panes, not just inside one target.
   One full-bounds `DropDelegate` (`dropUpdated(info:)`) over the panes area supplies the
   same stream `PaneDrag` carries today, so `PaneDragPreview` keeps working unchanged.
3. **No landing animation control.** The drop finishes with the system's own "return"
   animation on the snapshot. The existing `droppedLayout` hand-off already animates the
   real pane into place; the system animation must be suppressed (accept the drop, return
   `true`, and let the layout animate).
4. **Drag threshold and header buttons.** `DragGesture(minimumDistance:)` currently
   arbitrates between clicking header controls and starting a drag. `.draggable` has no
   threshold parameter; the hit area must exclude the controls instead.

## Target design

- `PaneTransfer: Transferable, Codable` — pane ID + source tab and workspace IDs, with a
  custom content type (`com.workspacekit.pane`) registered as an exported type.
- Header: `.draggable(PaneTransfer(…)) { dragPreview }` replaces `moveGesture`; the
  pointer styles stay on hover.
- Panes area: one `onDrop(of: [.pane], delegate: PaneAreaDropDelegate)` over the whole
  bounds. The delegate translates `DropInfo.location` into today's `PaneDrag` state, so
  `PaneDragPreview.target(for:in:)`, the gap-closed geometry, zones and the drop preview
  are reused verbatim. `performDrop` calls the same controller actions as `drop(in:)`.
- Tab bar items: `.dropDestination(for: PaneTransfer.self)` — replaces the "above the
  panes" new-tab zone with real per-tab targets, and keeps a "new tab" target at the end.
- Cancelled drops (outside any target): the session ends, `drag = nil`, layout springs
  back — same as today's ⎋ path.

## Phases

0. **Spike the feel (gate).** A throwaway branch drags one pane with
   `.draggable` + custom drag preview. Ship/stop decision on the lifted-pane visual:
   if the snapshot preview reads as a downgrade with animations on, stop and keep the
   custom gesture (document why); the rest of the plan only proceeds past this gate.
1. **Payload + destinations behind a preference.** Add `PaneTransfer`, the area
   `DropDelegate`, and a `usesNativePaneDrag` preference (default off). Both paths
   publish the same `PaneDrag` state, so the preview pipeline stays shared.
2. **Feature parity.** Escape/cancel, zones, swap, new-tab, autobalance, droppedLayout
   hand-off, reduced-motion behaviour. Extend `Test+PaneDragPreview` cases to run against
   the delegate's translation; add a `PaneTransfer` round-trip test.
3. **New capability.** Tab-bar drops (move pane to an existing tab) and cross-window
   drops within the app.
4. **Flip the default and delete.** Default the preference on; after a release of soak,
   remove `moveGesture`, the escape monitor, and the drag half of
   `PaneWindowDragGuard` (keep its hover half), then remove the preference.

## What stays regardless

- `PaneLayout` / `PaneGeometry` / `PaneDragPreview.target` — the drop *semantics* are
  layout math, independent of the gesture source.
- `PaneDividerView` resize dragging: a divider drag is a continuous resize, not a
  transfer; native drag and drop is the wrong tool there. It keeps its `DragGesture`.
- The zoom gesture (`MagnifyGesture`) and focus handling are untouched.

## Relation to the Grid POC (the branch below this one)

The Grid POC renders resting panes; dragging already lives outside its grid because
exyte/Grid refuses overlapping cells. Native drag and drop would not change that: the
drag preview layer stays an overlay in either renderer, so the two efforts are
independent and this migration does not depend on adopting Grid.
