# ActionKit

Describes an action once, beside the state it changes, and gives the interface a typed
constant to draw it from: its label, its icons, its sound and its keyboard shortcut.

```swift
import ActionKit

@Observable
final class ViewModel {
    @ToggleAction(
        label: "Toggle Sidebar",
        description: "Open or close the app's left sidebar",
        icon: [.symbol("sidebar.leading"), .symbol("sidebar.left", value: true)],
        sound: .tap,
        shortcut: [.key(.cmd), .key(.shift), .key(.w)]
    )
    var showSidebar = false
}
```

`@ToggleAction` writes `static let showSidebarAction: ToggleActionDescriptor` beside the
property. Read it anywhere, or hand it to the ready-made button:

```swift
ViewModel.showSidebarAction.label                    // "Toggle Sidebar"
ViewModel.showSidebarAction.symbolName(isOn: true)   // "sidebar.left"
ViewModel.showSidebarAction.shortcut?.displayString  // "⇧⌘W"

ToggleActionButton(ViewModel.showSidebarAction, isOn: model.showSidebar) {
    model.showSidebar.toggle()
}
```

## Arguments

| Argument | Takes | Notes |
| --- | --- | --- |
| `label` | `String` | Menus, buttons, VoiceOver, tips. |
| `description` | `String?` | Tooltips, accessibility hints, tutorials. |
| `icon` | `.symbol(name)` or a list | In a list, the first symbol without a `value:` stands for `true` and the rest for `false`, unless another symbol already claims `true`. A single symbol is drawn in both states. |
| `sound` | `ActionSound?` | See below. |
| `shortcut` | `.key(key)` or a list | Modifiers plus one key make a chord. A key written more than once makes a multi-press of that many presses, and the other keys are ignored. |

The macro checks what it can while compiling: the property must be a `Bool` in a type, a
chord can't have two keys, modifiers alone get a warning, and a symbol name the Mac doing
the build doesn't have gets a warning.

## Shortcuts

`actionShortcut(_:)` gives a view any shortcut SwiftUI can take. A multi-press has no SwiftUI
shortcut, so on macOS it's watched with `onMultiPress(_:perform:)`: anywhere the view is on
screen for a modifier key, and while the view has focus for any other key.

## Sounds

`ActionSound` has the fourteen cues of [cuelume](https://cuelume.dev), one for each job in
an interface: `tap`, `type`, `select`, `toggle`, `open`, `close`, `navigate`, `success`,
`warning`, `error`, `loading`, `ready`, `attention` and `count`. Pick one by its job; the
[cuelume guide](https://cuelume.dev/agents.md) has a table of which cue fits which moment.

Every cue comes in four themes: `default`, `mech`, `bubble` and `press`. Cues play in the
player's theme, and one cue can pin its own:

```swift
ActionSoundPlayer.shared.theme = .mech
ActionSound.success.themed(.bubble).play()
```

The audio is in `Sources/ActionKit/Resources/Sounds` as `<theme>-<cue>.wav`. cuelume is MIT
licensed (its licence is beside the files) and has no audio files of its own: its cues are
synthesis code. The files were rendered with `Scripts/render-cuelume-sounds.mjs`, which runs
cuelume's own offline renderer; run it again to pick up a new cuelume release.

For a sound of your own, add the file to the app and name it:

```swift
extension ActionSound {
    static let chime = ActionSound(fileName: "chime", fileExtension: "caf")
}
```

## Testing

```sh
swift test --package-path Packages/ActionKit
```
