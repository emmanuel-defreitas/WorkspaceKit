# ``ActionKit``

Describe an action once and reuse its label, icon, keyboard shortcut, and sound across SwiftUI controls.

## Overview

Use a toggle descriptor for a Boolean preference. Use standalone shortcuts and sounds for momentary actions such as closing a pane. The host decides what happens when a control runs.

## Topics

### Recipes

- <doc:ToggleActions>
- <doc:ShortcutsAndSounds>

### Descriptors, macros and views

- ``ToggleAction(label:description:icon:sound:shortcut:)``
- ``ToggleActionDescriptor``
- ``ToggleActionButton``
- ``ActionIcon``
- ``ActionIconSet``

### Keyboard handling

- ``ActionKey``
- ``ActionShortcut``
- ``ActionShortcutKind``
- ``MultiPressDetector``

### Sound effects

- ``ActionSound``
- ``ActionSoundPlayer``
- ``ActionSoundTheme``
