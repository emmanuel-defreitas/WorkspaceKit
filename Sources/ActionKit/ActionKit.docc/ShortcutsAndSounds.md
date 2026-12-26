# Handle shortcuts and play feedback

Separate simultaneous key chords from repeated presses of a single key.

## Register a shortcut

```swift
let split: ActionShortcut = [.key(.cmd), .key(.d)]
let twice: ActionShortcut = [.key(.shift), .key(.shift)]

Button("Split", action: splitPane)
    .actionShortcut(split)
    .onMultiPress(twice, perform: showSwitcher)
```

``ActionShortcutKind`` interprets a chord as modifiers plus the first non-modifier. Modifiers alone cannot trigger a chord. If a key repeats, the first repeated key determines the multi-press count and other keys are ignored. Use `displayString` for a hint and `keyboardShortcut` for a representable SwiftUI chord.

`.actionShortcut(_:)` applies the chord. `.onMultiPress(_:perform:)` listens for repeated modifier transitions or key-down events on a focused view. Earlier non-modifier presses pass through, so choose a shortcut that does not interfere with text entry. For a custom event source, feed monotonic timestamps to ``MultiPressDetector/press(at:)`` and call `reset()` when focus changes. ``ActionKey`` exposes glyphs, character equivalents, function-key numbers and modifier mappings.

## Choose a sound

```swift
let player = ActionSoundPlayer.shared
player.isEnabled = true
player.volume = 0.4
player.theme = .mech
player.preload([.open, .close, .toggle])
player.play(.open)
```

Set volume from zero to one. The default, mechanical (`.mech`), bubble and press themes share cue names. `ActionSound.tap.play()` uses the shared player. For a bundled app file, use `ActionSound(fileName: "Confirm", fileExtension: "wav")`. Check `url(in:)` when diagnosing a missing file. Playback skips unavailable files. Preload frequently used cues before the first interaction.

Use one playback path per control. For example, a toggle button already plays its descriptor’s sound. Set the shared player’s enabled state when your app’s interface sound preference changes.
