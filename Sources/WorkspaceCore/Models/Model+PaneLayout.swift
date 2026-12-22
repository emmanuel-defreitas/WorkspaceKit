//
//  Model+PaneLayout.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// How panes are arranged inside a tab, modeled on Rex's tiled layout: a binary tree whose
/// leaves are panes and whose nodes split their area in two at a ratio.
///
/// Every method returns a new tree and leaves the receiver alone, so a tab can swap its layout
/// in one assignment that SwiftUI animates as a whole.
nonisolated public indirect enum PaneLayout: Equatable, Codable, Sendable {
    /// A leaf referring to a pane in the tab’s content list.
    case pane(Pane.ID)
    /// A branch that divides a rectangle between two child layouts.
    case split(PaneSplit)

    // MARK: - Queries

    /// Pane IDs in reading order (left to right, top to bottom).
    public var paneIDs: [Pane.ID] {
        switch self {
        case let .pane(id): [id]
        case let .split(split): split.first.paneIDs + split.second.paneIDs
        }
    }

    /// Checks whether a leaf in this tree has the requested identity.
    public func contains(_ paneID: Pane.ID) -> Bool {
        switch self {
        case let .pane(id): id == paneID
        case let .split(split): split.first.contains(paneID) || split.second.contains(paneID)
        }
    }

    /// How many panes sit side by side along an axis: same-axis splits add up, cross-axis
    /// splits take the larger side.
    public func spanCount(along axis: PaneAxis) -> Int {
        switch self {
        case .pane:
            1
        case let .split(split) where split.axis == axis:
            split.first.spanCount(along: axis) + split.second.spanCount(along: axis)
        case let .split(split):
            max(split.first.spanCount(along: axis), split.second.spanCount(along: axis))
        }
    }

    /// The smallest length this subtree fits in along an axis, given each pane's minimum and
    /// the gap between panes.
    public func minimumLength(along axis: PaneAxis, paneMinimum: CGFloat, gap: CGFloat) -> CGFloat {
        let count = CGFloat(spanCount(along: axis))
        return count * paneMinimum + (count - 1) * gap
    }

    // MARK: - Adding and removing panes

    /// Replaces the pane with a split holding it and `newPane` on the given side.
    public func splitting(_ paneID: Pane.ID, with newPane: Pane.ID, on side: PaneEdge, splitID: UUID) -> PaneLayout {
        switch self {
        case let .pane(id) where id == paneID:
            let existing = PaneLayout.pane(id)
            let added = PaneLayout.pane(newPane)
            return .split(PaneSplit(
                id: splitID,
                axis: side.axis,
                ratio: 0.5,
                first: side.isLeading ? added : existing,
                second: side.isLeading ? existing : added
            ))
        case .pane:
            return self
        case var .split(split):
            split.first = split.first.splitting(paneID, with: newPane, on: side, splitID: splitID)
            split.second = split.second.splitting(paneID, with: newPane, on: side, splitID: splitID)
            return .split(split)
        }
    }

    /// Removes the pane; its sibling takes the whole area of their split.
    /// Returns `nil` when the pane was the only one left.
    public func removing(_ paneID: Pane.ID) -> PaneLayout? {
        switch self {
        case let .pane(id):
            return id == paneID ? nil : self
        case var .split(split):
            guard let first = split.first.removing(paneID) else { return split.second }
            guard let second = split.second.removing(paneID) else { return split.first }
            split.first = first
            split.second = second
            return .split(split)
        }
    }

    /// Trades the places of two panes, leaving every split as it was.
    public func swapping(_ first: Pane.ID, _ second: Pane.ID) -> PaneLayout {
        switch self {
        case let .pane(id) where id == first:
            return .pane(second)
        case let .pane(id) where id == second:
            return .pane(first)
        case .pane:
            return self
        case var .split(split):
            split.first = split.first.swapping(first, second)
            split.second = split.second.swapping(first, second)
            return .split(split)
        }
    }

    // MARK: - Resizing

    /// Sets one split's ratio and pins it, as dragging its divider does.
    public func settingRatio(_ ratio: CGFloat, ofSplit splitID: PaneSplit.ID) -> PaneLayout {
        mapSplits { split in
            guard split.id == splitID else { return }
            split.ratio = ratio
            split.isPinned = true
        }
    }

    /// Lays `ratios` over the tree without pinning anything. Views use this for the ratio a
    /// divider has while it's being dragged, before the drag is committed.
    public func overridingRatios(_ ratios: [PaneSplit.ID: CGFloat]) -> PaneLayout {
        guard !ratios.isEmpty else { return self }
        return mapSplits { split in
            if let ratio = ratios[split.id] { split.ratio = ratio }
        }
    }

    /// Gives every pane in each split an equal share, counting panes in nested splits along
    /// the same axis, so three side-by-side panes each get a third.
    ///
    /// `keepingPinned`: `true` leaves splits whose divider was dragged where they
    ///   are, which is what autobalancing wants. `false` evens those out too and unpins them.
    public func equalized(keepingPinned: Bool = true) -> PaneLayout {
        switch self {
        case .pane:
            return self
        case var .split(split):
            split.first = split.first.equalized(keepingPinned: keepingPinned)
            split.second = split.second.equalized(keepingPinned: keepingPinned)
            if keepingPinned, split.isPinned { return .split(split) }
            let firstCount = CGFloat(split.first.spanCount(along: split.axis))
            let secondCount = CGFloat(split.second.spanCount(along: split.axis))
            split.ratio = firstCount / (firstCount + secondCount)
            split.isPinned = false
            return .split(split)
        }
    }

    /// Equalizes the subtree rooted at one split, leaving the rest of the layout alone.
    public func equalizingSplit(_ splitID: PaneSplit.ID) -> PaneLayout {
        switch self {
        case .pane:
            return self
        case let .split(split) where split.id == splitID:
            return equalized(keepingPinned: false)
        case var .split(split):
            split.first = split.first.equalizingSplit(splitID)
            split.second = split.second.equalizingSplit(splitID)
            return .split(split)
        }
    }

    // MARK: - Helpers

    private func mapSplits(_ transform: (inout PaneSplit) -> Void) -> PaneLayout {
        switch self {
        case .pane:
            return self
        case var .split(split):
            transform(&split)
            split.first = split.first.mapSplits(transform)
            split.second = split.second.mapSplits(transform)
            return .split(split)
        }
    }
}
