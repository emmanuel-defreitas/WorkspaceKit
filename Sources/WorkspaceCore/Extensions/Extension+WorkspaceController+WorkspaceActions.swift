//
//  Extension+WorkspaceController+WorkspaceActions.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation

/// What people do to whole workspaces.
public extension WorkspaceController {

    /// Opens a workspace with one tab, and shows it.
    func newWorkspace() {
        updateCollection { $0.add() }
    }

    /// Shows a workspace in the current collection by ID.
    func selectWorkspace(_ workspaceID: Workspace.ID) {
        updateCollection { $0.select(workspaceID) }
    }

    /// Closes a workspace and its tabs. Closing the last one leaves a fresh one.
    func closeWorkspace(_ workspaceID: Workspace.ID) {
        updateCollection { $0.close(workspaceID) }
    }
}
