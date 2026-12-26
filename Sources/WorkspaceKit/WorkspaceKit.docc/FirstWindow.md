# Create a window with Swift Package Manager

Connect the same controller and preferences to a SwiftUI scene and its commands.

## Choose products

The manifest uses Swift tools 6.3, declares macOS 26 and iOS 26, and builds compiler plugins with SwiftSyntax 604. Use a compatible Xcode toolchain. The window integrations use AppKit. This guide targets macOS. Build the example with the macOS 27 SDK.

In Xcode, add `https://github.com/emmanuel-defreitas/WorkspaceKit.git` and select `WorkspaceKit` and `WorkspaceCore` for the Mac target. For a Swift package using this documentation snapshot, put the first entry in package dependencies and the product entries in target dependencies. Pin a tested revision when shipping.

```swift
.package(url: "https://github.com/emmanuel-defreitas/WorkspaceKit.git",
         branch: "feat/pane-drag-poc")

.product(name: "WorkspaceKit", package: "WorkspaceKit")
.product(name: "WorkspaceCore", package: "WorkspaceKit")
```

Add `WorkspaceUI` if you import the icon, chat, or control types directly. Add `ActionKit` for custom commands. Import the product that declares a macro, leaving the compiler plugin targets to SwiftPM.

## Run a minimal app

```swift
import SwiftUI
import WorkspaceCore
import WorkspaceKit

@main
struct NotesApp: App {
    @State private var controller = WorkspaceController()

    var body: some Scene {
        Window("Notes", id: "notes") {
            WorkspaceView { pane in
                Text(pane.title)
                    .padding(.top, PaneTheme.headerHeight)
            }
            .frame(minWidth: 720, minHeight: 480)
            .environment(controller)
            .environment(controller.preferences)
            .toolbar {
                Button("Sidebar", systemImage: "sidebar.leading") {
                    controller.toggleSidebar()
                }
            }
        }
        .commands {
            PaneCommands(controller: controller, preferences: controller.preferences)
        }
    }
}
```

Choose **Panes → Split Right**. Two independent pane titles appear. Drag the divider, double-click to balance it, then press Shift-Command-Return twice. Replace `Text` with a document keyed by `pane.id` in <doc:ContentAndMacros>.

## Decide who owns state

The default controller persists a collection using Boutique. For separate windows, scope each controller, preferences and storage suite to its window. An app-wide controller intentionally shares selection. If a document already owns the collection, supply synchronous `read` and `write` closures as described in the WorkspaceCore persistence guide.

On screens that temporarily replace the workspace, set `showsWorkspace` on ``PaneCommands`` to false. The Panes menu stays visible with its items disabled. The app owns tab creation shortcuts, custom toolbars, and inspector presentation.
