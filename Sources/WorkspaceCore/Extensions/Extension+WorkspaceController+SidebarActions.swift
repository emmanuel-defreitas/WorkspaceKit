//
//  Extension+WorkspaceController+SidebarActions.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Boutique
import SwiftUI

/// What people do to the sidebar.
public extension WorkspaceController {

    /// Collapses the sidebar toward the leading edge, or brings it back. The workspace's
    /// background fades out and in with it, at the pace of the pane motion.
    func toggleSidebar() {
        withAnimation(preferences.animation) { preferences.$isSidebarVisible.toggle() }
    }

    /// Slides the inspector in from the trailing edge, or back out, at the same pace.
    func toggleInspector() {
        withAnimation(preferences.animation) { preferences.$isInspectorVisible.toggle() }
    }

    // MARK: - Tabs in the list

    /// Folds a tab's section in the sidebar down to its name, or opens it again.
    func toggleCollapsed(_ tabID: WorkspaceTab.ID, of workspaceID: Workspace.ID) {
        updateCollection { collection in
            collection.update(workspaceID) { workspace in
                workspace.updateTab(tabID) { $0.isCollapsed.toggle() }
            }
        }
    }

    // MARK: - Panes in the list

    /// The pane at a place, or `nil` once it has closed or its tab has moved.
    func pane(at place: PanePlace) -> Pane? {
        workspaces.first { $0.id == place.workspaceID }?
            .tabs.first { $0.id == place.tabID }?
            .pane(place.paneID)
    }

    /// The place of the pane that has focus in the tab on show.
    var focusedPlace: PanePlace? {
        guard let tab = selectedTab, let paneID = tab.focusedPaneID else { return nil }
        return PanePlace(workspaceID: workspace.id, tabID: tab.id, paneID: paneID)
    }

    /// Goes to a pane wherever it lives.
    func showPane(at place: PanePlace) {
        showPane(place.paneID, inTab: place.tabID, of: place.workspaceID)
    }

    /// Closes a pane wherever it lives. Closing a tab's only pane closes the tab.
    func closePane(at place: PanePlace) {
        let autobalance = preferences.autobalancesSplits
        updateCollection { collection in
            collection.update(place.workspaceID) {
                $0.closePane(place.paneID, inTab: place.tabID, autobalance: autobalance)
            }
        }
    }

    /// Gives a pane a new title. A blank name leaves the title as it was.
    func renamePane(at place: PanePlace, to name: String) {
        updateCollection(.none) { collection in
            collection.update(place.workspaceID) { workspace in
                workspace.updateTab(place.tabID) { $0.renamePane(place.paneID, to: name) }
            }
        }
    }
}
