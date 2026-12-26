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

    /// Every tiled pane, the tab it's in, and the area of that tab's layout it fills.
    ///
    /// Regions come in reading order: tabs, then each tab's panes left to right, top to bottom.
    var paneRegions: [PaneRegion] {
        tabs.flatMap { tab in
            let frames = tab.visibleLayout.unitFrames()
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
        /// The current tab, or nil while a named workspace is awaiting its first tab.
    var selectedTab: WorkspaceTab? { tabs.first { $0.id == selectedTabID } }

        /// The selected tab’s position in the ordered tab array.
    var selectedTabIndex: Int? { tabs.firstIndex { $0.id == selectedTabID } }

        /// How many tabs can be pinned: what the stacked badge at the start of the tab bar
        /// can show a card for.
    static let maxPinnedTabs = 3

        /// The ordered prefix of tabs pinned in this workspace.
    var pinnedTabs: [WorkspaceTab] { tabs.filter(\.isPinned) }

        /// True while one more tab can be pinned.
    var canPinTab: Bool { pinnedTabs.count < Self.maxPinnedTabs }

        /// The pinned tab the stacked badge shows in front: the one on show, or the first.
    var frontPinnedTab: WorkspaceTab? {
        let pinned = pinnedTabs
        return pinned.first { $0.id == selectedTabID } ?? pinned.first
    }

        /// The tabs of the tab bar: every tab that isn't pinned.
    var unpinnedTabs: [WorkspaceTab] { tabs.filter { !$0.isPinned } }

        /// Returns the position of a tab ID, or nil if the tab has gone away.
    func index(of tabID: WorkspaceTab.ID) -> Int? { tabs.firstIndex { $0.id == tabID } }

        /// A new, untitled pane. It belongs to no tab until one takes it.
    func makePane() -> Pane {
        let taken = Set(tabs.flatMap(\.panes).map(\.title))
        return Pane(title: Pane.untitledTitle(avoiding: taken))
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
