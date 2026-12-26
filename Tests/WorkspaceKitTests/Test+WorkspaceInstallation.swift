import SwiftUI
import Testing
import WorkspaceCore
import WorkspaceKit

@MainActor
private enum Explorer {
    @Paneable struct FileExplorer: View {
        @Environment(\.paneContext) private var context
        var body: some View { Text(context?.pane.title ?? "Files") }
    }
}

@MainActor
private enum Library {
    @Workspace(title: "Library", panes: [PaneKind(rawValue: "file_explorer")])
    struct ReadingRoom {}
}

@MainActor
struct WorkspaceInstallationTests {
    @Test func documentedMacrosInstallOnceAndExposeFlatKinds() {
        var collection = WorkspaceCollection.starter()
        Library.install(in: &collection)
        let installed = collection
        Library.install(in: &collection)
        #expect(collection == installed)
        #expect(collection.selected.id == Library.workspaceID)
        #expect(collection.selected.tabs.count == 1)
        #expect(Library.allowedPaneKinds == [PaneKind(rawValue: "file_explorer")])
        let registry = PaneKindRegistry()
        Explorer.register(in: registry, constrain: Library.workspaceID)
        #expect(registry.kinds.contains(Explorer.paneKind))
    }
}
