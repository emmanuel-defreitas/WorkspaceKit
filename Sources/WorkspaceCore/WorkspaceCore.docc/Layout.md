# Measure panes and predict a drop

Choose unit coordinates for comparisons across tabs and points for a rendered window.

## Read the split tree

A ``PaneLayout`` leaf stores a pane ID. A split carries two subtrees, a ratio for the first child, an axis and a pin flag. Horizontal places children side by side. Vertical stacks them. `PaneEdge` maps each side to its axis, opposite edge, leading position and menu direction.

```swift
import CoreGraphics
import WorkspaceCore

let left = Pane(title: "Map")
let right = Pane(title: "Legend")
let pair = FixedPanes.columns(left, right, ratio: 0.65)
let bounds = CGRect(x: 0, y: 0, width: 920, height: 600)
let geometry = pair.layout.geometry(in: bounds, gap: 8)
let mapFrame = geometry.panes[left.id]
let reachesTopLeft = geometry.location(of: left.id)?.corners.topLeading
```

``FixedPanes`` also supports `single` for a one-pane route. For an interactive tab, mutate the tab so the tree and pane list remain synchronized. A bare `PaneSplit.divide` divides without a gap. In measured geometry, each ``PaneSplitPlacement`` reports the enclosing rectangle, available length after the gap, and first child's length. Use those values for divider hit testing.

## Locate panes

- `unitFrames(in:)` expresses layout proportions without relying on a window size. `workspace.paneRegions` pairs each pane with its tab and normalized frame.
- `topLeadingPanes(tolerance:)` selects panes whose centers lie in the leading and upper halves and sorts them by leading distance. It can include panes that do not touch a physical corner.
- `geometry.location(of:)` reports the center in points and actual outer corners touched. A full-size pane touches all four. A missing ID returns nil.
- `neighbour(of:toward:wraps:)` answers directional focus requests. Disable wrapping to stop at an outside edge.

## Validate and preview changes

Use `minimumLength(along:paneMinimum:gap:)` and `spanCount(along:)` for sizing. Prefer the controller’s `canSplit` for interactive checks. The tab caps pane count at five. `PaneTheme.minimumSize` and `PaneTheme.gap` define the standard dimensions.

A host implementing custom interactions can create a ``PaneDrag`` in the named pane coordinate space. Pass it to `geometry(in:gap:lifting:)` to measure remaining targets with the original gap closed. A ``PaneDropTarget`` either names a pane with an edge or swap zone, or requests a new tab. Apply `move(_:onto:zone:autobalance:)` to a **copy** of the tab to preview a destination. Commit only once via the controller.

For custom dividers, `overridingRatios` overlays temporary lengths. Commit with `resizeSplit(_:to:)`. `equalized(keepingPinned:)` balances a tree and `equalizingSplit` targets one divider. Value transformations for splitting, removing and swapping return new layouts. Check that every remaining leaf has a matching pane.
