//
//  Extension+WorkspaceController+TabActions.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Boutique
import SwiftUI

/// What people do to tabs.
public extension WorkspaceController {

    /// Opens a tab with one new pane at the end of the tab bar, and selects it. The tab goes
    /// away again if another one is shown before anything is done to it.
    func newTab() {
        update { $0.addTab() }
    }

    /// Shows the tab with this identity in the current workspace.
    func selectTab(_ tabID: WorkspaceTab.ID) {
        update { $0.selectTab(tabID) }
    }

    /// Selects the tab at a position, counting from zero.
    func selectTab(at index: Int) {
        update { $0.selectTab(at: index) }
    }

    /// Selects the next (`1`) or previous (`-1`) tab, wrapping at either end.
    func selectAdjacentTab(step: Int) {
        update { $0.selectAdjacentTab(step: step) }
    }

    /// Closes a tab, or the selected one when none is named.
    func closeTab(_ tabID: WorkspaceTab.ID? = nil) {
        update { workspace in
            workspace.closeTab(tabID ?? workspace.selectedTabID)
        }
    }

    /// Keeps the named tab and closes the others in this workspace.
    func closeOtherTabs(keeping tabID: WorkspaceTab.ID) {
        update { $0.closeOtherTabs(keeping: tabID) }
    }

    /// Moves a tab to a new position among all the tabs, counting from zero.
    func moveTab(_ tabID: WorkspaceTab.ID, toIndex index: Int) {
        update { $0.moveTab(tabID, toIndex: index) }
    }

    /// What a click on the pinned tabs' badge does. One pinned tab is shown. Several are
    /// listed: the sidebar opens on its tabs, with Pinned unfolded.
    func openPinnedTabs() {
        let pinned = pinnedTabs
        guard pinned.count > 1 else {
            if let tab = pinned.first { selectTab(tab.id) }
            return
        }
        withAnimation(preferences.animation) {
            preferences.$isSidebarVisible.set(true)
            preferences.$sidebarSection.set(.tabs)
            preferences.$isPinnedSectionCollapsed.set(false)
        }
    }

    /// Pins a tab, or unpins a pinned one. Acts on the selected tab when none is named.
    /// Pinning does nothing once ``Workspace/maxPinnedTabs`` tabs are pinned.
    func togglePinned(_ tabID: WorkspaceTab.ID? = nil) {
        update { workspace in
            let id = tabID ?? workspace.selectedTabID
            guard let tab = workspace.tabs.first(where: { $0.id == id }) else { return }
            workspace.setPinned(!tab.isPinned, for: id)
        }
    }

    /// Names a tab by hand. An empty name puts the focused pane's title back.
    func renameTab(_ tabID: WorkspaceTab.ID, to name: String) {
        update(.none) { $0.renameTab(tabID, to: name) }
    }

    // MARK: - Between workspaces

    /// Moves a tab of the workspace that's showing to the end of another one.
    func moveTab(_ tabID: WorkspaceTab.ID, toWorkspace workspaceID: Workspace.ID) {
        updateCollection { $0.moveTab(tabID, from: $0.selectedID, to: workspaceID) }
    }

    /// Moves a tab of the workspace that's showing to a workspace of its own, and shows it.
    func moveTabToNewWorkspace(_ tabID: WorkspaceTab.ID) {
        updateCollection { $0.moveTabToNewWorkspace(tabID, from: $0.selectedID) }
    }
}
