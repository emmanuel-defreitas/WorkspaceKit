# Turn a setting into a command

Generate metadata beside a Boolean property and reuse it in a button.

```swift
import SwiftUI
import ActionKit

struct Settings {
    @ToggleAction(label: "Inspector", description: "Show or hide details",
                  icon: .symbol("sidebar.trailing"),
                  sound: .toggle, shortcut: .key(.f5))
    var showInspector = false
}

struct InspectorButton: View {
    @State private var settings = Settings()

    var body: some View {
        ToggleActionButton(Settings.showInspectorAction,
                           isOn: settings.showInspector) {
            settings.showInspector.toggle()
        }
    }
}
```

The macro generates a static, nonisolated ``ToggleActionDescriptor`` named after the property plus `Action`. It inherits the property’s access level. Its ID is the property name. Use a single Bool declaration. The closure still owns the mutation.

## Customize the label and icon

Use `localizedLabel` and `localizedDescription` when building your own menu item. `icon(isOn:)` and `symbolName(isOn:)` choose the icon for the current value. A single unlabeled symbol works for either state. In a set, the first unspecified icon represents true unless another icon already claims true. The remaining unspecified icons represent false.

```swift
let icons: ActionIconSet<Bool> = [
    .symbol("eye", value: true), .symbol("eye.slash", value: false)
]
let visible = icons.resolvedForToggle.icon(for: true)
```

Use the explicit descriptor initializer for a dynamic catalog. Let ``ToggleActionButton`` handle its sound and ordinary shortcut. If a menu already owns that shortcut, pass `usesShortcut: false` to the button.
