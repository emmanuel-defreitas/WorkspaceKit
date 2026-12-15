# WorkspaceKit verification

Verified on December 14, 2026 with the installed Xcode 27.2 SDK and Swift 6.4 toolchain.

| Check | Result |
| --- | --- |
| `rtk make build` | Passed; no compiler warnings |
| `rtk make ios` | Passed; no compiler warnings |
| `rtk make test` | Passed: 81 tests across local packages and the app, including 25 WorkspaceKit tests |
| `rtk make test-ui` | Passed: four real macOS mouse/keyboard tests |
| Xcode `docbuild` | Passed; zero WorkspaceCore/WorkspaceKit documentation warnings |

## UI coverage

The standalone host uses its own observable collection and an isolated preferences suite.
Tests cover divider dragging and double-click balancing, header dragging to swap stable pane
identities, splitting, click/keyboard focus, zoom/restore, and window activation preserving focus.
The mouse tests use XCTest's macOS `click(forDuration:thenDragTo:)` API.

`PaneAppearanceTests` compares PNG renders against the original effective pane surface body:
light/dark appearance, focused/unfocused panes, and active/inactive window environments
(eight combinations). The full sidebar and every app route are not pixel-baseline tested.
The original inactive-pane preference currently does not alter the pane surface; that
baseline behavior remains unchanged.

## Integration checks

The controller's external-store initializer directly reads observable host properties and
writes synchronously. A detached Binding was found to suppress UI observation and was removed;
real split/focus tests exercise the final direct-read API. Boutique restoration tests retain
the original collection key, preference keys, field names, and legacy icon decoding.
Corpora explicitly selects original Jiggicons; the standalone host uses asset-free SF Symbols.
No pane drag algorithm changes were required. Two existing unmatched-parenthesis errors in
the pane header and fixed-route pane call were corrected to make the extracted app build.

## Diagnostics and artifacts

Package test setup reports the existing SwifterSwift manifest's deprecated watchOS 4 target.
The UI run also reported stale derived-data paths after the test build was moved under the
ignored `build/` directory; all four tests completed successfully. Full-workspace DocC emits
warnings from other modules; neither new documentation catalog emits warnings.

The final UI result is in:
`build/UITests/Logs/Test/Test-WorkspaceKitUITests-2026.12.14_22-39-00--0800.xcresult`.
DocC archives are in `build/Build/Products/Debug/WorkspaceCore.doccarchive` and
`build/Build/Products/Debug/WorkspaceKit.doccarchive`.

Reproduce documentation with:

```sh
rtk xcodebuild -workspace CorporaProject.xcworkspace -scheme Corpora \
  -destination 'platform=macOS' -derivedDataPath build docbuild
```
