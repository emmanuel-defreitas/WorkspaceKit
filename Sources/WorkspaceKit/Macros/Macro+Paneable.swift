//
//  Macro+Paneable.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import WorkspaceCore

/// A view that can be opened as a pane.
///
/// Expands into:
/// - `static let paneKind: PaneKind` — the kind's stable identifier, from the view's
///   name (`FileExplorer` into `file_explorer`).
/// - `static func register(in:constrain:)` — adds the kind and its renderer to a
///   `PaneKindRegistry`; the renderer injects ``PaneContext`` into the view.
///
/// The host then registers the view once and opens it by kind:
///
///     @Paneable
///     struct FileExplorer: View {
///         @Environment(\.paneContext) private var paneContext: PaneContext?
///
///         var body: some View { Text("Explorer") }
///     }
///
///     registry.register(in: …)   // or `FileExplorer.register(in: registry)`
///     workspace.openPane(of: FileExplorer.paneKind)
@attached(peer, names: named(paneKind), named(register))
public macro Paneable() =
    #externalMacro(module: "WorkspaceKitMacros", type: "PaneableMacro")
