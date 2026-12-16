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
    /// Constrained kinds are only listed by pane menus; opening one directly still works.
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
        guard panesSize != .zero else { return tab.canAddPane }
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

    // MARK: - Focus

    /// `isDeliberate`: `false` when focus only followed the pointer, which leaves
    ///   a new tab untouched.
    func focusPane(_ paneID: Pane.ID, isDeliberate: Bool = true) {
        update(.focus) { $0.updateSelectedTab(touching: isDeliberate) { $0.focus(paneID) } }
    }

    /// Goes to a pane in any tab: selects the tab and focuses the pane.
    func showPane(_ paneID: Pane.ID, inTab tabID: WorkspaceTab.ID) {
        update(.focus) { workspace in
            workspace.updateTab(tabID) { $0.focus(paneID) }
            workspace.selectTab(tabID)
        }
    }

    /// Goes to a pane in any workspace: shows the workspace, selects the tab, focuses the pane.
    func showPane(_ paneID: Pane.ID, inTab tabID: WorkspaceTab.ID, of workspaceID: Workspace.ID) {
        updateCollection(.focus) { collection in
            collection.select(workspaceID)
            collection.updateSelected { workspace in
                workspace.updateTab(tabID) { $0.focus(paneID) }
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
