//
//  Model+PaneContext.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import Observation
import SwiftUI

/// What a pane view sees while it renders: its pane and its surroundings.
///
/// Pane controls (split, close, zoom) already sit in the kit's pane header, so a pane
/// view normally reads this only for its own data. It exists so a `@Paneable` view,
/// or any view composed outside the workspace, can act on itself.
@MainActor
@Observable
public final class PaneContext {

    /// Identifies this context's pane.
    /// - Warning: **Experimental.** The public surface of this type may change.
    public let pane: Pane

    /// Acts on the pane: zoom, moves, and the tab it belongs to. Set per pane.
    /// - Warning: **Experimental.** The public surface of this type may change.
    public let controller: WorkspaceController

    /// The workspace the pane is constrained to, when the host constrained it.
    /// - Warning: **Experimental.** The public surface of this type may change.
    public let workspaceID: Workspace.ID?

    /// True while the pane is showing and focused.
    public var isFocused: Bool {
        controller.selectedTab?.focusedPaneID == pane.id
    }

    init(pane: Pane, controller: WorkspaceController, workspaceID: Workspace.ID?) {
        self.pane = pane
        self.controller = controller
        self.workspaceID = workspaceID
    }
}

public extension EnvironmentValues {
    /// The pane this view renders, when the workspace or a pane renderer supplied one.
    @Entry var paneContext: PaneContext? = nil
}
