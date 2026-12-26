//
//  Model+WorkspaceTab.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation
import TabRouting

/// One tab of a workspace and the tiled panes inside it: what Rex calls a window.
///
/// Rules this type keeps:
/// - There is always at least one pane. Removing the last one is refused, so the caller can
///   close the tab instead.
/// - ``focusedPaneID`` and ``zoomedPaneID`` always name a pane in the layout, or are `nil`.
/// - A pane that opens or moves takes focus, and restores the layout if a pane was zoomed,
///   since the new arrangement has to be seen.
/// - There are never more than ``maximumPaneCount`` panes. A split past that is refused.
///
/// What the tab can be asked without changing it is in `WorkspaceTab+Queries.swift`.
nonisolated public struct WorkspaceTab: RoutableTab, Equatable, Codable, Sendable {
    /// The most panes one tab tiles.
    public static let maximumPaneCount = 5

    public let id: UUID
    /// A name given by hand. `nil` shows the focused pane's title instead.
    public var customTitle: String?
    /// The tab's panes, in the order they were opened.
    public private(set) var panes: [Pane]
    /// A split tree with one leaf for every pane in this tab.
    public private(set) var layout: PaneLayout
    /// Panes parked at the bottom of this tab. Their splits stay in ``layout`` for restoration.
    public private(set) var minimizedPaneIDs: Set<Pane.ID> = []
    /// The pane targeted by commands that omit a pane ID.
    public private(set) var focusedPaneID: Pane.ID?
    /// The pane filling the tab, with the rest of the layout hidden behind it.
    public private(set) var zoomedPaneID: Pane.ID?
    /// Folds the tab's section in the sidebar down to its name.
    public var isCollapsed = false
    /// Keeps the tab in the badge at the start of the tab bar and under Pinned in the sidebar.
    /// ``Workspace`` sets it, since pinning also moves the tab.
    public var isPinned = false
    /// True from the moment New Tab opens the tab until something is done to it.
    /// ``Workspace`` discards such a tab when another one is shown.
    public var isUntouched = false

    /// The kind each pane show, keyed by its stable identity. Panes left out show the
    /// workspace's default kind. Saved with the tab; a save without it reads empty.
    public private(set) var paneKinds: [Pane.ID: PaneKind] = [:]

    /// A tab holding one pane.
    public init(id: UUID = UUID(), pane: Pane) {
        self.id = id
        self.panes = [pane]
        self.layout = .pane(pane.id)
        self.focusedPaneID = pane.id
    }

    /// Reads a saved tab. One saved before a property existed opens with that property's
    /// default instead of failing, which would drop every saved workspace.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        customTitle = try container.decodeIfPresent(String.self, forKey: .customTitle)
        panes = try container.decode([Pane].self, forKey: .panes)
        layout = try container.decode(PaneLayout.self, forKey: .layout)
        focusedPaneID = try container.decodeIfPresent(Pane.ID.self, forKey: .focusedPaneID)
        zoomedPaneID = try container.decodeIfPresent(Pane.ID.self, forKey: .zoomedPaneID)
        isCollapsed = try container.decodeIfPresent(Bool.self, forKey: .isCollapsed) ?? false
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isUntouched = try container.decodeIfPresent(Bool.self, forKey: .isUntouched) ?? false
        paneKinds = try container.decodeIfPresent([Pane.ID: PaneKind].self, forKey: .paneKinds) ?? [:]
        let minimized = try container.decodeIfPresent(Set<Pane.ID>.self, forKey: .minimizedPaneIDs) ?? []
        minimizedPaneIDs = minimized.intersection(layout.paneIDs)
        if let active = zoomedPaneID ?? focusedPaneID ?? layout.paneIDs.first {
            minimizedPaneIDs.remove(active)
        }
    }

    // MARK: - Kinds

    /// Records the kind a pane shows. Panes opened by hand need no entry.
    public mutating func register(_ kind: PaneKind, for paneID: Pane.ID) {
        paneKinds[paneID] = kind
    }

    /// A closed pane's kind goes away with it.
    public mutating func forgetKind(of paneID: Pane.ID) {
        paneKinds[paneID] = nil
    }

    // MARK: - Focus

    /// Focus events from a disappearing header must not undo a minimize.
    public mutating func focus(_ paneID: Pane.ID) {
        guard visibleLayout.contains(paneID) else { return }
        focusedPaneID = paneID
    }

    /// Moves focus to the neighbouring pane on that side. The other panes are hidden while one
    /// is zoomed, so focus stays put then.
    public mutating func moveFocus(toward edge: PaneEdge, wraps: Bool = true) {
        guard zoomedPaneID == nil, let current = focusedPaneID,
              let next = visibleLayout.neighbour(of: current, toward: edge, wraps: wraps)
        else { return }
        focusedPaneID = next
    }

    /// Steps focus through the panes in reading order, wrapping at either end.
    public mutating func focusAdjacentPane(step: Int) {
        let ids = visibleLayout.paneIDs
        guard zoomedPaneID == nil, ids.count > 1,
              let index = focusedPaneID.flatMap({ ids.firstIndex(of: $0) })
        else { return }
        focusedPaneID = ids[((index + step) % ids.count + ids.count) % ids.count]
    }

    // MARK: - Minimizing

    /// Parks a pane without closing its document or changing its saved split ratios.
    public mutating func minimize(_ paneID: Pane.ID) {
        guard canMinimize, visibleLayout.contains(paneID) else { return }
        let next = neighbour(of: paneID)
        minimizedPaneIDs.insert(paneID)
        if zoomedPaneID == paneID || !canZoom { zoomedPaneID = nil }
        if focusedPaneID == paneID {
            focusedPaneID = next ?? visibleLayout.paneIDs.first
        }
    }

    /// Reveals a pane selected from the floating bar or sidebar and gives it focus.
    public mutating func show(_ paneID: Pane.ID) {
        guard layout.contains(paneID) else { return }
        minimizedPaneIDs.remove(paneID)
        if zoomedPaneID != paneID { zoomedPaneID = nil }
        focusedPaneID = paneID
    }

    private func neighbour(of paneID: Pane.ID) -> Pane.ID? {
        let before = visibleLayout
        return [PaneEdge.left, .top, .right, .bottom]
            .lazy
            .compactMap { before.neighbour(of: paneID, toward: $0, wraps: false) }
            .first
    }

    // MARK: - Opening and closing panes

    /// Puts `pane` beside another one and focuses it.
    ///
    /// `autobalance`: `true` evens out the tab's panes afterwards, keeping dividers
    ///   that were dragged by hand.
    public mutating func split(_ paneID: Pane.ID, toward edge: PaneEdge, adding pane: Pane, autobalance: Bool) {
        guard canAddPane, visibleLayout.contains(paneID), self.pane(pane.id) == nil else { return }
        panes.append(pane)
        let split = layout.splitting(paneID, with: pane.id, on: edge, splitID: UUID())
        layout = autobalance ? split.equalized() : split
        focusedPaneID = pane.id
        zoomedPaneID = nil
    }

    /// Takes a pane out of the layout and returns it, moving focus to the neighbour that takes
    /// its place. Returns `nil` when the pane isn't there or is the last one.
    @discardableResult
    public mutating func remove(_ paneID: Pane.ID, autobalance: Bool) -> Pane? {
        guard let index = panes.firstIndex(where: { $0.id == paneID }),
              let remaining = layout.removing(paneID)
        else { return nil }
        let next = focusedPaneID == paneID ? neighbour(of: paneID) : nil
        layout = autobalance ? remaining.equalized() : remaining
        let pane = panes.remove(at: index)
        minimizedPaneIDs.remove(paneID)
        // Closing the last visible pane brings back the first parked document.
        if minimizedPaneIDs.count == panes.count, let first = layout.paneIDs.first {
            minimizedPaneIDs.remove(first)
        }
        if focusedPaneID == paneID {
            focusedPaneID = next ?? visibleLayout.paneIDs.first
        }
        if zoomedPaneID == paneID || !canZoom {
            zoomedPaneID = nil
        }
        return pane
    }

    // MARK: - Renaming

    /// Gives a pane a new title. A blank name leaves the title as it was.
    public mutating func renamePane(_ paneID: Pane.ID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = panes.firstIndex(where: { $0.id == paneID }) else { return }
        panes[index].title = trimmed
    }

    // MARK: - Zooming

    /// Zooms the pane to fill the tab, or restores the layout if it's already zoomed.
    public mutating func toggleZoom(_ paneID: Pane.ID) {
        guard canZoom, visibleLayout.contains(paneID) else { return }
        zoomedPaneID = zoomedPaneID == paneID ? nil : paneID
        focusedPaneID = paneID
    }

    // MARK: - Moving panes

    /// Drops a pane onto another one: on a side of it, or in its place.
    public mutating func move(_ paneID: Pane.ID, onto target: Pane.ID, zone: PaneDropZone, autobalance: Bool) {
        let visible = visibleLayout
        guard paneID != target, visible.contains(paneID), visible.contains(target) else { return }
        switch zone {
        case .swap:
            layout = layout.swapping(paneID, target)
        case let .edge(edge):
            guard let pane = remove(paneID, autobalance: false) else { return }
            split(target, toward: edge, adding: pane, autobalance: autobalance)
        }
        focusedPaneID = paneID
        zoomedPaneID = nil
    }

    // MARK: - Resizing

    /// Sets a split's ratio after its divider was dragged. The view has already clamped the
    /// ratio to the panes' minimum sizes; this only keeps it inside the split.
    public mutating func setRatio(_ ratio: CGFloat, ofSplit splitID: PaneSplit.ID) {
        layout = layout.settingRatio(min(max(ratio, 0.02), 0.98), ofSplit: splitID)
    }

    /// Shares one split's area evenly between its panes.
    public mutating func balanceSplit(_ splitID: PaneSplit.ID) {
        layout = layout.equalizingSplit(splitID)
    }

    /// Shares every split's area evenly, including the ones dragged by hand.
    public mutating func balance() {
        layout = layout.equalized(keepingPinned: false)
    }
}

public extension WorkspaceTab {

#if DEBUG
    /// A sample tab with a single pane titled Test for development previews.
    static let DUMMY_TAB = WorkspaceTab(id: UUID.init(), pane: .init(title: "Test"))
#endif

}
