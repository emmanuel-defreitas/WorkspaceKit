# Assemble navigation and toolbars

Match the control to the space available and keep navigation selection in one place.

## Choose an icon and layout

Use ``Icon/symbol(_:)`` to wrap an SF Symbol. An icon encodes its name as a string. Render it through ``IconView`` with an outline, solid, duotone, or tonal variant. Choose a side length for the context. Set `isBold` for emphasis and use `playWhen` for the control's symbol effect. WorkspaceCore supplies predefined workspace icons.

```swift
import SwiftUI
import WorkspaceUI

struct Sections: View {
    enum Section: Hashable { case notes, photos }
    @State private var section = Section.notes

    var body: some View {
        SegmentedPickerView("Section", selection: $section, segments: [
            .init(.notes, title: "Notes", icon: .symbol(.book), count: 3),
            .init(.photos, title: "Images", icon: .symbol(.photo), count: 2)
        ])
    }
}
```

Give segments unique selection values. Update each count from the same collection the section displays. Use ``RailButtonView`` for a column of destinations, passing the current selection to `isSelected` and switching `showsLabel` off in compact layouts.

## Compose a toolbar

| Task | Component |
| --- | --- |
| Show a title, subtitle and glyph | ``ToolbarTitleView`` |
| Group icons for pinned tabs | ``TabBadgeView`` with tint, active and fanned state |
| Invoke an action | ``ButtonView`` using a title and icon, or an icon and accessible label |
| Adjust button density | Choose mini, small, medium or large. Styles include toolbar, icon-only, default and vertical. |
| Emphasize an action | Choose accent, outline, filled, ghost or link. Supply a tint and optional action sound. |

Use the public theme values to align adjacent custom controls with these components. ``ToolbarTheme`` and ``IconTheme`` describe title and symbol spacing. ``TabBadgeTheme`` controls card geometry, rotation and depth. ``SegmentedPickerTheme`` provides track and count colors for different appearances. ``RailTheme`` supplies rail spacing and inactive opacity.
