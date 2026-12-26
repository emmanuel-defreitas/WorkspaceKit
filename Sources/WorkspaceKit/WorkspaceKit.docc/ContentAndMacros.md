# Register pane content and named workspaces

Give a pane a stable identity, then choose between direct rendering and a kind registry.

## Keep editable data in the host

A pane stores a title, optional description, icon and ID. A single renderer can run for a live pane and again for a sidebar miniature. Avoid starting a second download or opening another document inside the renderer.

```swift
import SwiftUI
import WorkspaceKit
import WorkspaceCore

@Observable final class Notebook {
    var text: [Pane.ID: String] = [:]
}

struct EditorWindow: View {
    @State private var notebook = Notebook()

    var body: some View {
        WorkspaceView(notebook) { book, pane in
            TextEditor(text: Binding(
                get: { book.text[pane.id] ?? "" },
                set: { book.text[pane.id] = $0 }
            ))
            .padding(.top, PaneTheme.headerHeight)
        }
    }
}
```

Supply the environments from <doc:FirstWindow> around `EditorWindow`. Persist the notebook beside the layout if it should survive relaunches. Remove entries only when their IDs disappear from the entire collection. Moving a pane out of one tab can place it in another.

## Register a view once

Both macros generate static peers. Put each annotated type inside its own namespace so the generated names belong to that namespace. Import `WorkspaceKit`, `SwiftUI` and `WorkspaceCore`.

```swift
@MainActor enum Explorer {
    @Paneable struct FileExplorer: View {
        @Environment(\.paneContext) private var context
        var body: some View { Text(context?.pane.title ?? "Files") }
    }
}

@MainActor enum Library {
    @Workspace(title: "Library", panes: [PaneKind(rawValue: "file_explorer")])
    struct ReadingRoom {}
}
```

``Paneable()`` requires a view struct with a body that can be initialized without arguments. It derives `file_explorer` from `FileExplorer`. The renderer injects the pane, controller, optional workspace ID and focus query through `\.paneContext`. With manual registration the closure receives the same context directly.

``Workspace(title:description:panes:)`` derives the workspace ID from the nested type name, so changing that name changes identity. The optional description becomes `workspaceDescription`. Pass a literal list of `PaneKind` expressions for `allowedPaneKinds`. That list is metadata. Apply constraints when you register the renderer.

```swift
@MainActor func prepare(_ controller: WorkspaceController, registry: PaneKindRegistry) {
    controller.updateCollection { Library.install(in: &$0) }
    controller.selectWorkspace(Library.workspaceID)
    controller.paneKindRegistry = registry
    Explorer.register(in: registry, constrain: Library.workspaceID)
    controller.openPane(of: Explorer.paneKind, title: "Files")
}
```

Call installation at startup. It creates one tab only on first install. Put `openPane` in a user action if repeated launches should preserve the layout exactly. The controller's registry reference is weak. Keep a strong reference for the window's lifetime.

## Choose how to display registered kinds

Use a renderer that looks up the saved kind, or pass the registry to a standalone ``PanesView`` with `.environment(\.paneKindRegistry, registry)`. The content store takes precedence over the registry. Explicitly handle the default untitled kind if you want a scratchpad.

```swift
WorkspaceView { pane in
    let kind = controller.kind(of: pane.id)
    if kind != PaneKind(),
       let view = registry.view(for: kind, pane: pane, controller: controller,
                                workspaceID: controller.workspace.id) {
        view.padding(.top, PaneTheme.headerHeight)
    } else {
        Text(pane.title)
    }
}
```

Register kinds before restoring content. Use `controller.allowedPaneKinds()` for menus. A workspace without an allowlist accepts all registered kinds. For a constrained workspace the set of registrations with that workspace ID is its allowlist. Opening a disallowed kind falls back to the workspace default.

For a tab with one pane use `controller.newTab(kind:)`. When moving content across tabs, keep host state keyed by pane ID and reapply any tab-specific kind mapping that you require.
