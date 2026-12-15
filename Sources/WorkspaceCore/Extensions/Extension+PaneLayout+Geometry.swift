//
//  Extension+PaneLayout+Geometry.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

// MARK: - Measuring a layout

nonisolated public extension PaneLayout {
    /// Close the gap beneath the lifted pane without changing the saved split tree.
    func geometry(in rect: CGRect, gap: CGFloat, lifting drag: PaneDrag?) -> PaneGeometry {
        let original = geometry(in: rect, gap: gap)
        guard let drag, let source = original.panes[drag.paneID],
            let remaining = removing(drag.paneID)
        else { return original }

        var result = remaining.geometry(in: rect, gap: gap)
        result.panes[drag.paneID] = source.offsetBy(
            dx: drag.location.x - drag.startLocation.x,
            dy: drag.location.y - drag.startLocation.y
        )
        return result
    }

    /// Where every pane and split sits in `rect`, in points, with `gap` between neighbours.
    ///
    /// Views lay panes out from this flat list, so a pane keeps its view when the tree around
    /// it changes.
    func geometry(in rect: CGRect, gap: CGFloat) -> PaneGeometry {
        switch self {
        case let .pane(id):
            return PaneGeometry(panes: [id: rect], splits: [])
        case let .split(split):
            let isHorizontal = split.axis == .horizontal
            let total = isHorizontal ? rect.width : rect.height
            let available = max(total - gap, 0)
            let firstLength = available * split.ratio
            let secondLength = available - firstLength
            let first = isHorizontal
                ? CGRect(x: rect.minX, y: rect.minY, width: firstLength, height: rect.height)
                : CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: firstLength)
            let second = isHorizontal
                ? CGRect(x: first.maxX + gap, y: rect.minY, width: secondLength, height: rect.height)
                : CGRect(x: rect.minX, y: first.maxY + gap, width: rect.width, height: secondLength)
            let firstGeometry = split.first.geometry(in: first, gap: gap)
            let secondGeometry = split.second.geometry(in: second, gap: gap)
            return PaneGeometry(
                panes: firstGeometry.panes.merging(secondGeometry.panes) { current, _ in current },
                splits: [PaneSplitPlacement(split: split, rect: rect, available: available, firstLength: firstLength)]
                    + firstGeometry.splits + secondGeometry.splits
            )
        }
    }

    /// Each pane's frame in unit coordinates (origin top-left, the whole layout is 0...1),
    /// like the `rect` Rex reports for every block.
    func unitFrames(in rect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)) -> [Pane.ID: CGRect] {
        switch self {
        case let .pane(id):
            return [id: rect]
        case let .split(split):
            let (first, second) = split.divide(rect)
            return split.first.unitFrames(in: first)
                .merging(split.second.unitFrames(in: second)) { current, _ in current }
        }
    }
}

// MARK: - Finding neighbours

nonisolated public extension PaneLayout {
    /// The pane the given edge of `paneID` leads to, picked the way Rex moves focus: the
    /// nearest pane on that side, preferring the one that overlaps it most.
    ///
    /// `wraps`: `true` continues from the opposite edge of the layout when no pane
    ///   lies in that direction, which is Rex's default.
    func neighbour(of paneID: Pane.ID, toward edge: PaneEdge, wraps: Bool) -> Pane.ID? {
        let frames = unitFrames()
        guard let origin = frames[paneID] else { return nil }
        let tolerance = 0.0001

        /// How much of the pane's side the other frame shares.
        func overlap(with frame: CGRect) -> CGFloat {
            switch edge.axis {
            case .horizontal: min(origin.maxY, frame.maxY) - max(origin.minY, frame.minY)
            case .vertical: min(origin.maxX, frame.maxX) - max(origin.minX, frame.minX)
            }
        }

        /// The space between the pane and a frame on that side; `nil` for a frame that isn't
        /// on that side at all.
        func distance(to frame: CGRect) -> CGFloat? {
            let gap: CGFloat = switch edge {
            case .left: origin.minX - frame.maxX
            case .right: frame.minX - origin.maxX
            case .top: origin.minY - frame.maxY
            case .bottom: frame.minY - origin.maxY
            }
            return gap >= -tolerance ? gap : nil
        }

        /// How far a frame is from the edge of the layout focus wraps around to.
        func wrapDistance(to frame: CGRect) -> CGFloat {
            switch edge {
            case .left: 1 - frame.maxX
            case .right: frame.minX
            case .top: 1 - frame.maxY
            case .bottom: frame.minY
            }
        }

        var best: (id: Pane.ID, distance: CGFloat, overlap: CGFloat)?
        func consider(_ id: Pane.ID, distance: CGFloat, overlap shared: CGFloat) {
            if let current = best {
                let isCloser = distance < current.distance - tolerance
                let isTiedAndOverlapsMore = abs(distance - current.distance) <= tolerance && shared > current.overlap
                guard isCloser || isTiedAndOverlapsMore else { return }
            }
            best = (id, distance, shared)
        }

        // In reading order, so a tie between two equally good panes goes to the upper or
        // leading one, whatever order the dictionary is in.
        let others = paneIDs.filter { $0 != paneID }.compactMap { id in frames[id].map { (id, $0) } }
        for (id, frame) in others {
            let shared = overlap(with: frame)
            guard shared > tolerance, let gap = distance(to: frame) else { continue }
            consider(id, distance: gap, overlap: shared)
        }
        if best == nil, wraps {
            for (id, frame) in others {
                let shared = overlap(with: frame)
                guard shared > tolerance else { continue }
                consider(id, distance: wrapDistance(to: frame), overlap: shared)
            }
        }
        return best?.id
    }
}
