//
//  Macro+Workspace.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import WorkspaceCore

/// A named workspace the host can install once, with one default tab.
///
/// Expands into a stable, compile-time `workspaceID` (from the type name),
/// `title`, optional `workspaceDescription`, `allowedPaneKinds`, and
/// `install(in:)`. After the host installs it, its tabs, panes, and layout are
/// the user's, saved with the collection like any other workspace:
///
///     @Workspace(title: "File Explorer", panes: [.all, Reader.paneKind])
///     struct FileExplorer { }
///
///     FileExplorer.registerPaneKinds(in: registry)
///     workspace.updateCollection { FileExplorer.install(in: &$0) }
@attached(peer, names: named(workspaceID), named(title), named(workspaceDescription), named(allowedPaneKinds), named(install(in:)))
public macro Workspace(
    title: String,
    description: String? = nil,
    panes: [Any]? = nil
) = #externalMacro(module: "WorkspaceKitMacros", type: "WorkspaceMacro")
