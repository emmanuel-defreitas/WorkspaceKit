//
//  Model+PanePlace.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import Foundation

/// Where a pane lives: its workspace, its tab, and the pane itself.
///
/// It names a pane outside the tab that's showing, which a pane's id alone can't do. A place
/// goes stale when the pane closes or its tab moves to another workspace, so it's made when
/// it's needed and not kept.
nonisolated public struct PanePlace: Hashable, Codable, Sendable {
    /// Creates the workspace component from host inputs.
    public init(workspaceID: Workspace.ID, tabID: WorkspaceTab.ID, paneID: Pane.ID) { self.workspaceID = workspaceID; self.tabID = tabID; self.paneID = paneID }

    public let workspaceID: Workspace.ID
    public let tabID: WorkspaceTab.ID
    public let paneID: Pane.ID
}
