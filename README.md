<p align="center">
  <img src="Documentation/Media/logo.png" width="100" height="100" alt="">
</p>
<h1 align="center">WorkspaceKit</h1>
<p align="center">Build a macOS workspace where people can arrange SwiftUI views side by side.</p>
<p align="center">
  <a href="https://github.com/emmanuel-defreitas/WorkspaceKit/releases/tag/0.2.0"><img alt="Release 0.2.0" src="https://img.shields.io/badge/release-0.2.0-176b43"></a>
  <a href="https://github.com/emmanuel-defreitas/WorkspaceKit/blob/0.2.0/Package.swift"><img alt="Swift tools 6.3" src="https://img.shields.io/badge/Swift_tools-6.3-f05138"></a>
  <img alt="macOS 26 or later" src="https://img.shields.io/badge/macOS-26%2B-333333">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-3566ad"></a>
</p>
<p align="center">
  <a href="https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/"><strong>DocC guides and API reference</strong></a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/">Try Lunar Atlas in your browser</a> ·
  <a href="#run-lunar-atlas">Run on macOS</a> ·
  <a href="https://github.com/emmanuel-defreitas/WorkspaceKit/releases/tag/0.2.0">Release notes</a>
</p>

![Lunar Atlas pages through NASA photographs, zooms and restores a pane, moves the mission guide below the notes, and opens a scratchpad.](assets/WorkspaceKit-0.2.0.gif)

<p align="center">
  <a href="https://github.com/emmanuel-defreitas/WorkspaceKit/releases/download/0.2.0/WorkspaceKit-0.2.0.mp4">Watch the 22-second recording</a> ·
  <a href="https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/lunaratlas/">Follow the Lunar Atlas tutorial</a>
</p>

Your app supplies the documents. WorkspaceKit manages the panes, sidebar, pinned tabs and keyboard commands. Drag a title to preview the layout before you drop it. The other panes resize to show where it will land.

| In a workspace | Try this |
| --- | --- |
| Compare two documents | Press **⌘D** to split right or **⇧⌘D** to split down. |
| Give a pane more room | Drag a divider. Double-click it to balance the split. |
| Zoom and restore | Focus a pane and press **⇧⌘Return** twice. |
| Move or swap | Drag a title to an edge to insert, or to the center to swap. Press **Esc** to cancel. |

## Quick start

> This guide targets [0.2.0](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/0.2.0). The source on `main` is [0.1.4](https://github.com/emmanuel-defreitas/WorkspaceKit/blob/0.1.4/README.md). Choose the release tag in Xcode to follow along.

Use a macOS 26+ app target and an Xcode toolchain compatible with SwiftSyntax 604. The package uses Swift tools 6.3, SwiftUI and AppKit.

### 1. Add the package

In Xcode, choose **File → Add Package Dependencies**. Enter the URL below, select **0.2.0**, and add **WorkspaceKit** and **WorkspaceCore** to your app target.

```text
https://github.com/emmanuel-defreitas/WorkspaceKit.git
```

For Swift Package Manager, add this entry to the package dependencies.

```swift
.package(url: "https://github.com/emmanuel-defreitas/WorkspaceKit.git", .upToNextMinor(from: "0.2.0"))
```

Add both products to your target dependencies.

```swift
.product(name: "WorkspaceKit", package: "WorkspaceKit"),
.product(name: "WorkspaceCore", package: "WorkspaceKit")
```

> **Upgrading from 0.1.x?** Replace direct `CorporaUI` imports and product references with `WorkspaceUI`. Use `Icon.symbol(...)` for SF Symbols. Check the [saved icon migration notes](https://github.com/emmanuel-defreitas/WorkspaceKit/releases/tag/0.2.0) before resaving a workspace.

### 2. Create a window

Replace the app entry point with this example. The window and its **Panes** menu share one controller.

```swift
import SwiftUI
import WorkspaceCore
import WorkspaceKit

@main
struct NotesApp: App {
    @State private var workspace = WorkspaceController()
    @State private var notes: [Pane.ID: String] = [:]

    var body: some Scene {
        Window("Notes", id: "notes") {
            WorkspaceView { pane in
                TextEditor(text: Binding(
                    get: { notes[pane.id] ?? "" },
                    set: { notes[pane.id] = $0 }
                ))
                .padding(.top, PaneTheme.headerHeight)
            }
            .environment(workspace)
            .environment(workspace.preferences)
            .frame(minWidth: 800, minHeight: 500)
        }
        .commands {
            PaneCommands(controller: workspace, preferences: workspace.preferences)
        }
    }
}
```

### 3. Try two notes

Type in the first pane, press **⌘D**, and type a second note. Drag the second pane by its title. Each note travels with its `pane.id`.

The default controller saves the layout and preferences with Boutique. This example keeps text in memory. For persistent documents or multiple editor types, see [how to add panes and change their content](https://github.com/emmanuel-defreitas/WorkspaceKit/blob/0.2.0/README.md#add-panes-and-change-their-content).

## How the workspace fits together

`WorkspaceView` renders the selected tab and sidebar. `WorkspaceController` applies focus, split and move commands to the layout. SwiftUI can render a pane again for its sidebar preview, so keep document state outside the renderer.

| Product | What it provides |
| --- | --- |
| [WorkspaceKit](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/) | Workspace views, pane gestures, menus, `@Paneable` and `@Workspace` |
| [WorkspaceCore](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacecore/) | Layout, controller, preferences and persistence |
| [WorkspaceUI](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspaceui/) | Standalone controls, icons and popovers |
| [ActionKit](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/actionkit/) | Actions, toggle macros, shortcuts and sounds |

### Use your own store

If an observable document already owns the workspace collection, pass synchronous closures to the controller. Keep the document alive for the lifetime of the window.

```swift
let workspace = WorkspaceController(
    preferences: preferences,
    read: { document.workspaces },
    write: { document.workspaces = $0 }
)
```

### Customize a pane

Apply `.paneTitle()` to adapt title contrast over a photo. Supply a title to change the header without renaming the sidebar item.

```swift
Image("Earthrise")
    .resizable()
    .scaledToFill()
    .paneTitle("Earthrise")
```

[Register pane kinds](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/contentandmacros/) · [Compose a sidebar](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/composition/) · [Handle pane drags](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacekit/paneinteractions/) · [Connect a store](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacecore/storage/) · [Add a TabBarKit toolbar](https://emmanuel-defreitas.github.io/WorkspaceKit/documentation/workspacecore/navigation/)

## Run Lunar Atlas

[Open the MiniSwift snippet](https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/). Choose **Preview** to browse the Apollo 8 photos and try the scratchpad. Choose **Code** to edit the SwiftUI example. Reloading resets your changes.

The [sample app](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/0.2.0/Examples/Example) bundles a journal, three NASA photographs and a WebKit mission guide. It starts fresh on each launch.

1. Install [Tuist](https://tuist.dev) and Xcode with the macOS 27 SDK.
2. Clone the release and generate the Xcode project.

   ```sh
   git clone --branch 0.2.0 --depth 1 https://github.com/emmanuel-defreitas/WorkspaceKit.git
   cd WorkspaceKit/Examples/Example
   tuist generate
   ```

3. In Xcode, select **Example** on **My Mac** and press **⌘R**.

## Development

Work from [`dev`](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev) for the current package, tests and example. Use a release tag for a reproducible build.

| Directory | Contents |
| --- | --- |
| [Sources](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev/Sources) | Four library targets, two compiler plugins and the DocC catalogs |
| [Examples/Example](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev/Examples/Example) | Lunar Atlas scene, document store and pane renderers |
| [Tests](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev/Tests) | Swift Testing suites, XCTest macro tests and the UI test host |
| [scripts](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev/scripts) · [assets](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev/assets) | DocC build script, screenshots and recording instructions |

### Build and test

From the repository root on `dev`, run the same package checks as [CI](https://github.com/emmanuel-defreitas/WorkspaceKit/actions/workflows/ci.yml).

```sh
swift package dump-package
swift build -Xswiftc -warnings-as-errors
swift test
```

For drag changes, run `swift test --filter PaneDragPreviewTests`. To check documentation, run `./scripts/build-docs.sh` and open `.build/documentation/WorkspaceKit.doccarchive` in Xcode.

### Contributing

1. Branch from `dev` and keep app-specific state in the host. See [SampleLibrary](https://github.com/emmanuel-defreitas/WorkspaceKit/blob/dev/Examples/Example/Sources/Model+SampleLibrary.swift).
2. Give public SwiftUI views an explicit `public init`. Add tests alongside the behavior you change.
3. Open a pull request against `dev` with the checks you ran. For visible changes, include a screenshot or [short recording](https://github.com/emmanuel-defreitas/WorkspaceKit/blob/dev/assets/README.md).

## License

[MIT](LICENSE) © Emmanuel De Freitas. See the [photo credits](https://github.com/emmanuel-defreitas/WorkspaceKit/blob/0.2.0/Examples/Example/README.md#photo-credits) for the NASA images.
