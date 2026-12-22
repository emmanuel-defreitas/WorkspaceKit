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
    /// Combines the three persistent IDs needed to locate a pane across tabs and workspaces.
    public init(workspaceID: Workspace.ID, tabID: WorkspaceTab.ID, paneID: Pane.ID) { self.workspaceID = workspaceID; self.tabID = tabID; self.paneID = paneID }

    /// The workspace containing the tab.
    public let workspaceID: Workspace.ID
    /// The tab containing the addressed pane.
    public let tabID: WorkspaceTab.ID
    /// The content identity within the tab.
    public let paneID: Pane.ID
}
