//
//  Extension+WorkspaceTab+Queries.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import CoreGraphics
import Foundation

/// What a tab can be asked without changing it.
nonisolated public extension WorkspaceTab {

    /// Looks up a pane in this tab without changing focus.
    func pane(_ id: Pane.ID?) -> Pane? {
        guard let id else { return nil }
        return panes.first { $0.id == id }
    }

    /// The pane the tab speaks for: the focused one, or the first.
    var leadPane: Pane? { pane(focusedPaneID) ?? panes.first }

    /// What the tab bar shows.
    var title: String { customTitle ?? leadPane?.title ?? "" }

    /// The panes in reading order (left to right, top to bottom).
    var orderedPanes: [Pane] { layout.paneIDs.compactMap { pane($0) } }

    /// The tree used for tiling and hit testing. A minimized leaf yields its space to its sibling.
    var visibleLayout: PaneLayout {
        minimizedPaneIDs.reduce(layout) { tree, id in tree.removing(id) ?? tree }
    }

    /// Keep one pane available for editing and keyboard focus.
    var canMinimize: Bool { panes.count - minimizedPaneIDs.count > 1 }

    /// A lone pane already fills the tab, so there is nothing to zoom.
    var canZoom: Bool { panes.count - minimizedPaneIDs.count > 1 }

    /// Panes move only while there's another one to move beside, and none is zoomed.
    var canMovePanes: Bool { canZoom && zoomedPaneID == nil }

    /// What the tab holds, in a line: the description of the pane it speaks for.
    var summary: String? { leadPane?.description }

    /// False once the tab tiles ``maximumPaneCount`` panes.
    var canAddPane: Bool { panes.count < Self.maximumPaneCount }

    /// Whether a new pane fits on that side of a pane.
    ///
    /// The split is tried on a copy of the layout and measured in `size`. It fits when the
    /// tab has room for one more pane and no pane ends up smaller than `minimum`. With
    /// `autobalance`, the layout is measured as it is after evening out.
    func canSplit(
        _ paneID: Pane.ID, toward edge: PaneEdge,
        in size: CGSize, gap: CGFloat, minimum: CGSize, autobalance: Bool
    ) -> Bool {
        // A new split must still fit when all minimized panes are restored.
        guard canAddPane, visibleLayout.contains(paneID) else { return false }
        let split = layout.splitting(paneID, with: UUID(), on: edge, splitID: UUID())
        let frames = (autobalance ? split.equalized() : split)
            .geometry(in: CGRect(origin: .zero, size: size), gap: gap)
            .panes.values
        return frames.allSatisfy { $0.width >= minimum.width && $0.height >= minimum.height }
    }
}
