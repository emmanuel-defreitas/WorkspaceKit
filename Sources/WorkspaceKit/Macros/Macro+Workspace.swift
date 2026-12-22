//
//  Macro+Workspace.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import WorkspaceCore

/// Generates workspace metadata and an installer on the enclosing type.
///
/// ```swift
/// @MainActor enum Library {
///     @Workspace(title: "Library", panes: [PaneKind(rawValue: "file_explorer")])
///     struct ReadingRoom {}
/// }
/// ```
///
/// Call `Library.install(in: &collection)` to seed one tab on the first installation.
/// The nested type name determines the ID. Supply a literal list of pane kinds
/// for `allowedPaneKinds` and register their renderers separately.
@attached(peer, names: named(workspaceID), named(title), named(workspaceDescription), named(allowedPaneKinds), named(install(in:)))
public macro Workspace(
    title: String,
    description: String? = nil,
    panes: [Any]? = nil
) = #externalMacro(module: "WorkspaceKitMacros", type: "WorkspaceMacro")
