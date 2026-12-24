//
//  Extension+WorkspaceController+PaneActions.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation
import SwiftUI
import WorkspaceUI

// MARK: - Pane Actions
/// What people do to panes. Each intent names a pane, or leaves it out to mean the focused
/// pane of the selected tab, which is what the menu and keyboard shortcuts act on.
public extension WorkspaceController {

    // MARK: - Kind helpers
    /// The kinds pane menus show: every registered kind this workspace allows.
    func allowedPaneKinds(in workspaceID: Workspace.ID? = nil) -> [PaneKind] {
        let registry = paneKindRegistry
        guard let registry else { return [] }
        return registry.kinds.filter { kind in
            guard let allowed = registry.allowedByWorkspace[workspaceID ?? workspace.id] else { return true }
            return allowed.isEmpty || allowed.contains(kind)
        }
    }

    /// The saved kind of a pane, or the workspace's default.
    func kind(of paneID: Pane.ID) -> PaneKind {
        workspace.tabs.lazy
            .flatMap(\.paneKinds)
            .first(where: { $0.key == paneID })?.value
            ?? workspace.defaultPaneKind
    }

    /// Opens a pane of a registered kind beside the focused pane, then focuses it.
    /// The pane records its kind, so its view comes back after launch.
    /// A kind outside the workspace’s allowlist resolves to its default kind.
    func openPane(of kind: PaneKind, title: String? = nil, icon: Icon? = nil, toward edge: PaneEdge = .right) {
        let allowed = allowedPaneKinds()
        let kind = allowed.contains(kind) ? kind : workspace.defaultPaneKind
        let title = title ?? Pane.untitledTitle(avoiding: Set(tabs.flatMap(\.panes).map(\.title)))
        let pane = Pane(title: title, icon: icon)
        guard canSplit(toward: edge) else { return }
        let autobalance = preferences.autobalancesSplits
        update { workspace in
            guard let target = workspace.selectedTab?.focusedPaneID else { return }
            workspace.updateSelectedTab {
                $0.register(kind, for: pane.id)
                $0.split(target, toward: edge, adding: pane, autobalance: autobalance)
            }
        }
    }

    /// Opens a tab whose first pane shows a registered kind, then focuses it.
    func newTab(kind: PaneKind) {
        let allowed = allowedPaneKinds()
        let kind = allowed.contains(kind) ? kind : workspace.defaultPaneKind
        let pane = Pane(title: Pane.untitledTitle(avoiding: Set(tabs.flatMap(\.panes).map(\.title))))
        update { workspace in
            workspace.addTab(isUntouched: false)
            workspace.updateSelectedTab {
                $0.register(kind, for: pane.id)
            }
        }
    }

    // MARK: - Splitting and closing

    /// Whether a new pane fits on that side of a pane: the tab has fewer than
    /// ``WorkspaceTab/maximumPaneCount`` panes, and none would end up smaller than
    /// `PaneTheme.minimumSize` in the area the panes have now.
    func canSplit(_ paneID: Pane.ID? = nil, toward edge: PaneEdge) -> Bool {
        guard let tab = selectedTab, let target = paneID ?? tab.focusedPaneID else { return false }
        // Before the panes have been laid out there is no size to measure against.
        guard panesSize != .zero else { return tab.canAddPane && tab.visibleLayout.contains(target) }
        return tab.canSplit(
            target,
            toward: edge,
            in: panesSize,
            gap: PaneTheme.gap,
            minimum: PaneTheme.minimumSize,
            autobalance: preferences.autobalancesSplits
        )
    }

    /// Opens a new pane on the given side of a pane, and focuses it. Does nothing when the
    /// pane wouldn't fit (``canSplit(_:toward:)``).
    func splitPane(_ paneID: Pane.ID? = nil, toward edge: PaneEdge) {
        guard canSplit(paneID, toward: edge) else { return }
        let autobalance = preferences.autobalancesSplits
        update { workspace in
            guard let target = paneID ?? workspace.selectedTab?.focusedPaneID else { return }
            let pane = workspace.makePane()
            workspace.updateSelectedTab { $0.split(target, toward: edge, adding: pane, autobalance: autobalance) }
        }
    }

    /// Closes a pane. Closing a tab's only pane closes the tab, as Rex does.
    func closePane(_ paneID: Pane.ID? = nil) {
        let autobalance = preferences.autobalancesSplits
        update { workspace in
            guard let tab = workspace.selectedTab, let target = paneID ?? tab.focusedPaneID else { return }
            guard tab.panes.count > 1 else {
                workspace.closeTab(tab.id)
                return
            }
            workspace.updateSelectedTab { tab in
                tab.forgetKind(of: target)
                tab.remove(target, autobalance: autobalance)
            }
        }
    }

    /// Moves a pane to its tab's floating bar, keeping its document open.
    func minimizePane(_ paneID: Pane.ID? = nil) {
        update { workspace in
            guard let target = paneID ?? workspace.selectedTab?.focusedPaneID else { return }
            workspace.updateSelectedTab { $0.minimize(target) }
        }
    }

    // MARK: - Focus
    /// `isDeliberate`: `false` when focus only followed the pointer, which leaves
    ///   a new tab untouched.
    func focusPane(_ paneID: Pane.ID, isDeliberate: Bool = true) {
        update(.focus) { $0.updateSelectedTab(touching: isDeliberate) { $0.focus(paneID) } }
    }

    /// Goes to a pane in any tab: selects the tab and focuses the pane.
    func showPane(_ paneID: Pane.ID, inTab tabID: WorkspaceTab.ID) {
        update(.focus) { workspace in
            workspace.updateTab(tabID) { $0.show(paneID) }
            workspace.selectTab(tabID)
        }
    }

    /// Goes to a pane in any workspace: shows the workspace, selects the tab, focuses the pane.
    func showPane(_ paneID: Pane.ID, inTab tabID: WorkspaceTab.ID, of workspaceID: Workspace.ID) {
        updateCollection(.focus) { collection in
            collection.select(workspaceID)
            collection.updateSelected { workspace in
                workspace.updateTab(tabID) { $0.show(paneID) }
                workspace.selectTab(tabID)
            }
        }
    }

    /// Moves focus to the neighbouring pane on that side, continuing from the opposite edge of
    /// the layout when no pane lies in that direction.
    func moveFocus(toward edge: PaneEdge) {
        update(.focus) { $0.updateSelectedTab { $0.moveFocus(toward: edge) } }
    }

    /// Steps focus to the next (`1`) or previous (`-1`) pane in reading order.
    func focusAdjacentPane(step: Int) {
        update(.focus) { $0.updateSelectedTab { $0.focusAdjacentPane(step: step) } }
    }

    // MARK: - Zooming

    /// Zooms a pane to fill the tab, or restores the layout if it's already zoomed.
    func toggleZoom(_ paneID: Pane.ID? = nil) {
        update { workspace in
            guard let target = paneID ?? workspace.selectedTab?.focusedPaneID else { return }
            workspace.updateSelectedTab { $0.toggleZoom(target) }
        }
    }

    // MARK: - Resizing

    /// Commits a divider drag. The view already shows the split at this ratio, so nothing
    /// animates.
    func resizeSplit(_ splitID: PaneSplit.ID, to ratio: CGFloat) {
        update(.none) { $0.updateSelectedTab { $0.setRatio(ratio, ofSplit: splitID) } }
    }

    /// Shares one split's area evenly between its panes.
    func balanceSplit(_ splitID: PaneSplit.ID) {
        update { $0.updateSelectedTab { $0.balanceSplit(splitID) } }
    }

    /// Shares every split's area evenly, including the ones dragged by hand.
    func balancePanes() {
        update { $0.updateSelectedTab { $0.balance() } }
    }

    // MARK: - Moving

    /// Drops a pane onto another one: on a side of it, or in its place.
    func movePane(_ paneID: Pane.ID, onto target: Pane.ID, zone: PaneDropZone) {
        let autobalance = preferences.autobalancesSplits
        update { $0.updateSelectedTab { $0.move(paneID, onto: target, zone: zone, autobalance: autobalance) } }
    }

    /// Gives a pane a tab of its own, right after the tab it leaves.
    func movePaneToNewTab(_ paneID: Pane.ID? = nil) {
        let autobalance = preferences.autobalancesSplits
        update { workspace in
            guard let tab = workspace.selectedTab, let target = paneID ?? tab.focusedPaneID else { return }
            workspace.movePaneToNewTab(target, from: tab.id, autobalance: autobalance)
        }
    }
}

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


// MARK: - Sidebar Actions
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

