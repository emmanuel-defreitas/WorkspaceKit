//
//  View+Panes.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI

/// Tiled, resizable panes, laid out like Rex's workspace.
///
/// - Panes split from their header buttons, their context menu, or the keyboard (⌘D splits
///   right, ⇧⌘D splits down). A new pane is uncovered from the outer edge while its
///   neighbour makes room at the same pace.
/// - Dragging the gap between two panes resizes them; double-clicking it shares that area
///   evenly again.
/// - Panes are laid out from a flat list keyed by pane ID, so a pane keeps its view, and
///   whatever it hosts, while splits and closes rearrange the tree around it.
/// - Clicking a pane focuses it; ⌥⌘ + arrow keys move focus to the neighbouring pane.
/// - ⇧⌘↩ zooms the focused pane to fill the tab and back.
/// - Dragging a pane's header onto another pane places it on that side, or swaps the two
///   when dropped in the middle. Dragged above the panes, it moves to a tab of its own.
public struct PanesView: View {
    /// Creates the workspace component from host inputs.
    public init(tab: WorkspaceTab) { self.tab = tab }

    public let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller
    @Namespace private var glassNamespace
    /// The pane being dragged by its header, while it is.
    @State private var drag: PaneDrag?
    /// Ratios of the dividers being dragged, laid over the saved layout until the drag ends.
    @State private var liveRatios: [PaneSplit.ID: CGFloat] = [:]
    /// A pane that was just restored from zoom, kept above the others while it shrinks back.
    @State private var raisedPaneID: Pane.ID?

    public var body: some View {
        GeometryReader { proxy in
            let bounds = CGRect(origin: .zero, size: proxy.size)
            let geometry = tab.layout.overridingRatios(liveRatios)
                .geometry(in: bounds, gap: PaneTheme.gap, lifting: drag)
            let zoomedPaneID = tab.zoomedPaneID
            let dropTarget = drag.flatMap { target(for: $0, in: geometry) }
            // Read off the saved layout, not the measured geometry, so a lifted pane keeps
            // its place while it's dragged.
            let unitFrames = tab.layout.unitFrames()

            ZStack(alignment: .topLeading) {
                ForEach(tab.panes) { pane in
                    let isLifted = drag?.paneID == pane.id
                    let isZoomed = zoomedPaneID == pane.id
                    let isHidden = zoomedPaneID != nil && !isZoomed
                    let frame = isZoomed ? bounds : geometry.panes[pane.id] ?? .zero
                    let isTopLeading = isZoomed || Self.isTopLeading(unitFrames[pane.id])
                    var width: CGFloat { isLifted ? frame.width / 1.5 : frame.width }
                    var height: CGFloat { isLifted ? frame.height / 1.5 : frame.height }

                    PaneCellView(
                        pane: pane, namespace: glassNamespace, tab: tab,
                        isTopLeading: isTopLeading, drag: $drag
                    ) {
                        drop(on: drag.flatMap { target(for: $0, in: geometry) })
                    }

                    .frame(width: width, height: height)
                    .offset(x: frame.minX, y: frame.minY)

                    // Panes are glass, so anything left under a zooming pane shows through
                    // it. The others fade out before it has grown over them, and fade back
                    // in once it has shrunk most of the way.
                    .animation(zoomFade(isHidden: isHidden)) { $0.opacity(isHidden ? 0 : 1) }
                    .allowsHitTesting(!isHidden)
                    .accessibilityHidden(isHidden)
                    .zIndex(isLifted ? 4 : (isZoomed || raisedPaneID == pane.id ? 1 : 0))
                    .transaction { if isLifted { $0.animation = nil } }
                    .transition(PaneReveal(frame: frame, edge: PaneReveal.outerEdge(of: frame, in: bounds)))

                }

                if zoomedPaneID == nil {
                    ForEach(geometry.splits) { placement in
                        divider(for: placement)
                    }
                }

                if drag != nil {
                    PaneDropPreview(target: dropTarget, geometry: geometry, bounds: bounds)
                        .animation(
                            controller.preferences.animation == nil ? nil : PaneTheme.dropAnimation,
                            value: dropTarget
                        )
                        .zIndex(dropTarget == .newTab ? 5 : 3)
                }
            }
            .frame(width: bounds.width, height: bounds.height, alignment: .topLeading)
            .coordinateSpace(.named(PaneDrag.space))
            .animation(controller.preferences.animation, value: drag?.paneID)
        }
        .onChange(of: tab.zoomedPaneID) { old, new in
            raise(restoredFrom: old, to: new)
        }
        // Not used to lay anything out here: the controller measures against it to decide
        // whether another pane fits. Set a turn later: the split buttons inside each pane's
        // glass read it, and changing it during layout updates that glass twice in a frame.
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
            Task { controller.panesSize = size }
        }
    }

    /// True when a pane's unit frame starts at the layout's top-leading corner.
    private static func isTopLeading(_ unitFrame: CGRect?) -> Bool {
        guard let unitFrame else { return false }
        return abs(unitFrame.minX) < 0.001 && abs(unitFrame.minY) < 0.001
    }

    // MARK: - Dividers

    private func divider(for placement: PaneSplitPlacement) -> some View {
        let splitID = placement.split.id
        return PaneDividerView(placement: placement) { ratio in
            liveRatios[splitID] = ratio
        } onDragEnded: {
            // Saved and cleared in the same update, so the divider doesn't jump.
            if let ratio = liveRatios[splitID] {
                controller.resizeSplit(splitID, to: ratio)
            }
            liveRatios[splitID] = nil
        } onBalance: {
            controller.balanceSplit(splitID)
        }
        .zIndex(2)
    }

    // MARK: - Zooming

    /// The fade of the panes a zoomed pane hides. `nil`, so they switch at once, while
    /// animations are off.
    private func zoomFade(isHidden: Bool) -> Animation? {
        guard controller.preferences.animation != nil else { return nil }
        return isHidden ? PaneTheme.zoomHide : PaneTheme.zoomReveal
    }

    /// Keeps a pane leaving zoom above the others until it has shrunk back into its place.
    private func raise(restoredFrom old: Pane.ID?, to new: Pane.ID?) {
        guard new == nil, let old else {
            raisedPaneID = new
            return
        }
        raisedPaneID = old
        Task {
            try? await Task.sleep(for: PaneTheme.zoomRestoreDuration)
            if raisedPaneID == old { raisedPaneID = nil }
        }
    }

    // MARK: - Dragging panes

    /// Where the dragged pane would land if dropped now: on the nearest side of the pane under
    /// the pointer, in that pane's place when the pointer is near its middle, or in a new tab
    /// when the pointer is above the panes.
    private func target(for drag: PaneDrag, in geometry: PaneGeometry) -> PaneDropTarget? {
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

    private func drop(on target: PaneDropTarget?) {
        guard let paneID = drag?.paneID else { return }
        drag = nil
        switch target {
        case let .pane(other, zone):
            controller.movePane(paneID, onto: other, zone: zone)
        case .newTab:
            controller.movePaneToNewTab(paneID)
        case nil:
            break
        }
    }
}
