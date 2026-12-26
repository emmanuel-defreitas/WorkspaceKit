//
//  View+PaneDropPreview.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// Resolve the pointer against the gap-closed layout before resizing any targets.
/// Otherwise the new gap under the pointer would undo its own preview on the next event.
struct PaneDragPreview {
    let target: PaneDropTarget?
    let geometry: PaneGeometry
    let landingFrame: CGRect?

    init(tab: WorkspaceTab, drag: PaneDrag, bounds: CGRect, autobalance: Bool) {
        let lifted = tab.visibleLayout.geometry(in: bounds, gap: PaneTheme.gap, lifting: drag)
        target = Self.target(for: drag, in: lifted)
        // Run the same move as the controller on a value copy. This accounts for
        // pinned dividers and autobalancing without writing to the workspace.
        var projected = tab
        switch target {
        case let .pane(id, zone):
            projected.move(drag.paneID, onto: id, zone: zone, autobalance: autobalance)
        case .newTab:
            projected.remove(drag.paneID, autobalance: autobalance)
        case nil:
            geometry = lifted
            landingFrame = nil
            return
        }

        var result = projected.visibleLayout.geometry(in: bounds, gap: PaneTheme.gap)
        landingFrame = result.panes[drag.paneID]
        result.panes[drag.paneID] = lifted.panes[drag.paneID]
        geometry = result
    }

    /// Where the dragged pane would land if dropped now: on the nearest side of the pane under
    /// the pointer, in that pane's place when the pointer is near its middle, or in a new tab
    /// when the pointer is above the panes.
    static func target(for drag: PaneDrag, in geometry: PaneGeometry) -> PaneDropTarget? {
        if drag.location.y < 0 {
            return .newTab
        }
        guard let (targetID, frame) = geometry.panes.first(where: {
            $0.key != drag.paneID && $0.value.contains(drag.location)
        }) else { return nil }

        let x = (drag.location.x - frame.minX) / max(frame.width, 1)
        let y = (drag.location.y - frame.minY) / max(frame.height, 1)
        let reach = PaneTheme.swapZoneReach
        if abs(x - 0.5) < reach, abs(y - 0.5) < reach {
            return .pane(targetID, .swap)
        }
        let distances: [(edge: PaneEdge, distance: CGFloat)] = [(.left, x), (.right, 1 - x), (.top, y), (.bottom, 1 - y)]
        guard let nearest = distances.min(by: { $0.distance < $1.distance }) else { return nil }
        return .pane(targetID, .edge(nearest.edge))
    }
}

/// The space reserved for the dragged pane, or the new-tab affordance.
struct PaneDropPreview: View {
    @Environment(\.workspaceIcons) private var icons

    let preview: PaneDragPreview
    let bounds: CGRect

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let rect = preview.landingFrame {
                PaneTheme.shape
                    .fill(PaneTheme.dropFill)
                    .strokeBorder(PaneTheme.dropStroke, lineWidth: 1.5)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            } else if preview.target == .newTab {
                Label { Text("Move to New Tab") } icon: { IconView(icon: icons.resolve(.newTab)) }
                    .font(.callout)
                    .fontWeight(.medium)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.regularMaterial, in: .capsule)
                    .overlay(Capsule().strokeBorder(PaneTheme.dropStroke, lineWidth: 1.5))
                    .frame(width: bounds.width)
                    .offset(y: 10)
            }
        }
        .frame(width: bounds.width, height: bounds.height, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
