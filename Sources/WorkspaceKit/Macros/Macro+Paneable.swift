//
//  Macro+Paneable.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import WorkspaceCore

/// Generates a stable pane kind and a renderer registration function on the enclosing type.
///
/// Nest a zero-argument SwiftUI view in a dedicated namespace. The renderer supplies
/// `PaneContext` through the environment. Renaming the view changes the saved kind.
///
/// ```swift
/// @MainActor enum Explorer {
///     @Paneable struct FileExplorer: View {
///         @Environment(\.paneContext) private var context
///         var body: some View { Text(context?.pane.title ?? "Files") }
///     }
/// }
/// ```
///
/// Call `Explorer.register(in: registry)` before opening `Explorer.paneKind`.
@attached(peer, names: named(paneKind), named(register))
public macro Paneable() =
    #externalMacro(module: "WorkspaceKitMacros", type: "PaneableMacro")
