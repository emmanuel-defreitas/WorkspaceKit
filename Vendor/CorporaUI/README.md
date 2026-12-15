# CorporaUI

The SwiftUI components Corpora is built from, with the icons they draw and the tokens they
are measured with. It has no code from the app in it, so it can move to a repository of
its own.

```swift
import CorporaUI

ButtonView("Save", variant: .accent) { save() }
ButtonView(icon: .symbol(.sidebarLeft), label: "Toggle Sidebar", style: .toolbar) { toggle() }
IconView(icon: .jiggicon("folder"), variant: .duotone)
```

## What's in it

| Folder | Holds |
| --- | --- |
| `Components/` | `ButtonView`, `RailButtonView`, `IconView`, `SegmentedPickerView`, `TabBadgeView`, `ToolbarTitleView` |
| `Components/Chat/` | `ChatMessageView`, `ChatComposerView`, `ChatTypingView`, `ChatEmptyView`, `ChatAssistantBadgeView`, `ChatIcons` |
| `Icons/` | `Icon`, `IconVariant`, and where a Jiggicon's drawing is found |
| `Models/` | `ChatMessage`, `ChatRole` |
| `Styles/` | One `Theme` enum per component: its sizes, colors and motion |

## Icons

An `Icon` is a [Jiggicons](https://jiggicons.com) drawing or an SF Symbol. An app names its
icons once, and its views use those names:

```swift
import CorporaUI
import SFSymbols

extension Icon {
    static let newTab = Icon.jiggicon("tab-add", menu: .plusSquareOnSquare)
    static let share = Icon.symbol(.squareAndArrowUp)
}
```

- `menu:` is the SF Symbol drawn in place of a Jiggicon where only system symbols are, such
  as a menu. Read it with `symbolName`.
- The free Jiggicons come with the Jiggicons package. The paid ones are added to the app
  with `npx jiggicons add <id>`, and are looked up in `Icon.drawings` (the main bundle).
  They are never part of this package.
- The chat views draw SF Symbols. Hand them an app's own icons with
  `.environment(\.chatIcons, ChatIcons(assistant:send:stop:))`.

## Building and testing

```sh
swift build
swift test
```

## Dependencies

- [ActionKit](../ActionKit), by path, for the sound a button plays. It has to be published
  before this package can be.
- [jiggicons-swift](https://github.com/adrianabelarde/jiggicons-swift)
- [SFSymbols](https://github.com/Rspoon3/SFSymbols)
