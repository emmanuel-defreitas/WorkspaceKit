//
//  Extension+Workspace+PaneRegions.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import CoreGraphics
import Foundation

/// What a workspace can be asked about where its panes sit, across every tab.
nonisolated public extension Workspace {

    /// A pane, the tab it is in, and the part of that tab's layout it occupies.
    typealias PaneRegion = (pane: Pane, tabID: WorkspaceTab.ID, region: PaneLayoutRegion)

    /// Every pane, the tab it's in, and the area of that tab's layout it fills.
    ///
    /// Regions come in reading order: tabs, then each tab's panes left to right, top to bottom.
    var paneRegions: [PaneRegion] {
        tabs.flatMap { tab in
            let frames = tab.layout.unitFrames()
            return tab.orderedPanes.compactMap { pane -> PaneRegion? in
                guard let frame = frames[pane.id] else { return nil }
                return PaneRegion(pane: pane, tabID: tab.id, region: PaneLayoutRegion(frame: frame))
            }
        }
    }

    /// The panes that sit in the layout's top-leading area, from the one nearest the
    /// top-leading edge to the one farthest from it.
    ///
    /// A pane counts when its middle is in the top-leading half of both axes, within
    /// `tolerance`. Ties keep reading order. Frames are the unit coordinates
    /// ``PaneLayout/unitFrames(in:)`` reports.
    func topLeadingPanes(tolerance: CGFloat = 0.0001) -> [PaneRegion] {
        paneRegions
            .filter { $0.region.isTopLeading(tolerance: tolerance) }
            .sorted { $0.region.distanceFromLeadingEdge < $1.region.distanceFromLeadingEdge }
    }
}

/// Where a pane of a tab's layout sits, in that layout's unit coordinates.
nonisolated public struct PaneLayoutRegion: Equatable, Sendable {

    /// The pane's frame in unit coordinates, origin at the layout's top-leading corner.
    public var frame: CGRect

    /// Describes a pane using a frame in normalized layout coordinates.
    public init(frame: CGRect) {
        self.frame = frame
    }

    /// True when the pane's middle is in the layout's top-leading half of both axes,
    /// within `tolerance`.
    public func isTopLeading(tolerance: CGFloat = 0.0001) -> Bool {
        frame.midX <= 0.5 + tolerance && frame.midY <= 0.5 + tolerance
    }

    /// How far the pane's leading edge is from the layout's leading edge.
    public var distanceFromLeadingEdge: CGFloat {
        frame.minX
    }
}
