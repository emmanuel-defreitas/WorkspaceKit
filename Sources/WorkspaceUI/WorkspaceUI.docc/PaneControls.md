# Build a pane options popover

Connect traffic lights, split choices, arrangement tiles, and custom commands to host actions.

## Supply options

The following view uses WorkspaceCore’s named icons and routing. The same controls work with plain closures. Install it in a header you own. The default WorkspaceKit header manages its own controls.

```swift
import SwiftUI
import WorkspaceCore
import WorkspaceUI

struct HeaderActions: View {
    @Environment(WorkspaceController.self) private var controller
    let tab: WorkspaceTab
    let pane: Pane

    var body: some View {
        let zoomed = tab.zoomedPaneID == pane.id
        PaneWindowControls(
            isZoomed: zoomed, canZoom: tab.canZoom,
            splits: [
                PaneSplitOption(icon: .splitRight, label: "Split Right",
                                isEnabled: controller.canSplit(pane.id, toward: .right)) {
                    controller.splitPane(pane.id, toward: .right)
                }
            ],
            arrangeOptions: [
                PaneSplitOption(icon: .splitColumns, label: "Balance") {
                    controller.balancePanes()
                }
            ],
            slots: [
                PaneWindowControlsSlot(icon: .newTab, title: "Move to New Tab",
                                       isEnabled: tab.panes.count > 1) {
                    controller.movePaneToNewTab(pane.id)
                }
            ],
            onMinimize: tab.canMinimize ? { controller.minimizePane(pane.id) } : nil,
            onZoom: { controller.toggleZoom(pane.id) },
            onClose: { controller.closePane(pane.id) }
        )
        .environment(\.canZoom, tab.canZoom)
        .environment(\.isZoomed, zoomed)
    }
}
```

Give each option a unique label and each slot a unique title. They identify rows. Attach behavior directly to the option's `action`. Use the corresponding `isEnabled` flags for disabled items.

The options light appears when zoom is available or the unzoomed pane has split or arrangement options. A slots-only configuration needs zoom enabled. The close light requires both split and arrangement choices while unzoomed. To present the menu independently, use ``PanePopover`` with the same option arrays. It reads `\.canZoom` and `\.isZoomed`. Provide the split, resize and drag environment flags where your surrounding controls consume `\.canSplit`, `\.canResize` and `\.isDragging`.

## Group traffic lights

```swift
HStack {
    Button("Close", action: close)
        .buttonStyle(.trafficLight(.onHover, role: .close))
        .help("Close pane")
    Button("Restore", action: restore)
        .buttonStyle(.trafficLight(.onHover, role: .resize, isExpanded: true))
        .help("Restore layout")
}
.panelControlGroup()
```

`.panelControlGroup()` shares hover feedback. Use `.always` for standard colored lights. The button style accepts a custom insettable shape, fill color and symbol. Include an accessible label because the style draws a glyph in place of the visible title.

On macOS, `.presentedWindowStyle(.transparent)` installs a ``WindowChrome`` background that clears the hosting window’s background color. The host still controls title bars, shadows, movement, and the lifetime of the window.
