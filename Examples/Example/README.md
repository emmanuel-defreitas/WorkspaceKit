# Example

A standalone macOS 26 example app for WorkspaceKit, generated with [Tuist](https://tuist.dev).

## Run it

```sh
cd Examples/Example
tuist generate        # creates and opens Example.xcworkspace
```

Then run the `Example` scheme in Xcode. The project references the repository root as a
local Swift package (`.package(path: "../..")`), so edits to WorkspaceKit show up on the next build.

From the command line:

```sh
xcodebuild -workspace Examples/Example/Example.xcworkspace -scheme Example \
  -destination 'platform=macOS' -derivedDataPath ExampleDerivedData build
open ExampleDerivedData/Build/Products/Debug/Example.app
```

The app opens titlebar-less with the WorkspaceKit sidebar visible and no top tab bar. `Panes → Split Right` starts the workspace actions.

## Design choices

- No top tab bar: WorkspaceKit deliberately installs no toolbar, and the example adds none.
- Sidebar visible: `WorkspacePreferences.isSidebarVisible` defaults to true.
- No titlebar: `Window` scene `.windowStyle(.hiddenTitleBar)`.
- Persistence is isolated to suite `co.exegia.WorkspaceKit.Example.state`.
