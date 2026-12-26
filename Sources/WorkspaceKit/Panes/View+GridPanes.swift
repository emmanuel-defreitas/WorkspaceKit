//
//  View+GridPanes.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/22/26.
//

import ExyteGrid
import WorkspaceCore
import SwiftUI

/// Experimental: ``PanesView`` rendered through the exyte/Grid layout container instead of
/// explicit frames. A proof of concept, not a replacement; ``PanesView`` stays the default.
///
/// The tab's split tree is still measured by ``PaneLayout/geometry(in:gap:)``; the measured
/// frames are then projected onto a grid (see `PaneGridProjection`), so the grid is a second
/// renderer of the same geometry, not a second layout engine. What the projection cannot
/// express, this view keeps out of the grid:
///
/// - Rows are quantized: exyte/Grid takes a track template on one axis only, so columns are
///   exact and each horizontal edge snaps to one of 240 implicit rows.
/// - A dragged or zoomed pane leaves the grid for an absolute overlay, because the grid
///   refuses overlapping cells. Leaving the grid changes the pane's view identity, so its
///   content view is recreated where ``PanesView`` would keep it alive.
/// - Dividers, the drop preview and the new-tab affordance stay absolutely positioned.
public struct GridPanesView: View {
    /// Lays out the supplied tab using the controller and preferences from the environment.
    public init(tab: WorkspaceTab) { self.tab = tab }

    /// The selected tab whose layout, focus and zoom state determine the pane cells.
    public let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller
    @Namespace private var glassNamespace
    /// The pane being dragged by its header, while it is.
    @State private var drag: PaneDrag?
    /// The controller writes synchronously, but the parent may deliver the updated
    /// tab one layout pass after the gesture ends.
    @State private var droppedLayout: PaneLayout?
    /// Ratios of the dividers being dragged, laid over the saved layout until the drag ends.
    @State private var liveRatios: [PaneSplit.ID: CGFloat] = [:]

    public var body: some View {
        GeometryReader { proxy in
            let bounds = CGRect(origin: .zero, size: proxy.size)
            let zoomedPaneID = tab.zoomedPaneID
            let preview = drag.map {
                PaneDragPreview(
                    tab: tab, drag: $0, bounds: bounds,
                    autobalance: controller.preferences.autobalancesSplits
                )
            }
            let geometry = preview?.geometry ?? (droppedLayout ?? tab.visibleLayout).overridingRatios(liveRatios)
                .geometry(in: bounds, gap: PaneTheme.gap)
            // The grid tiles the resting panes; a dragged or zoomed pane overlays it.
            let elevatedID = drag?.paneID ?? zoomedPaneID
            let projection = PaneGridProjection(geometry: tiled(geometry, excluding: elevatedID))

            ZStack(alignment: .topLeading) {
                if let projection {
                    paneGrid(projection, geometry: geometry, bounds: bounds, zoomedPaneID: zoomedPaneID)
                        .frame(width: bounds.width, height: bounds.height, alignment: .topLeading)
                }

                if let pane = tab.panes.first(where: { $0.id == elevatedID }) {
                    elevated(pane, geometry: geometry, bounds: bounds, zoomedPaneID: zoomedPaneID)
                }

                // Preview dividers are temporary and cannot be resized.
                if zoomedPaneID == nil && drag == nil {
                    ForEach(geometry.splits) { placement in
                        divider(for: placement)
                    }
                }

                if let preview {
                    PaneDropPreview(preview: preview, bounds: bounds)
                        .zIndex(preview.target == .newTab ? 5 : 3)
                }
            }
            .frame(width: bounds.width, height: bounds.height, alignment: .topLeading)
            .coordinateSpace(.named(PaneDrag.space))
            .animation(controller.preferences.animation == nil ? nil : PaneTheme.dropAnimation,
                       value: preview?.target)
            .animation(controller.preferences.animation, value: drag?.paneID)
        }
        // The panes' own controls reach the bar here, as a minimized pane has no header.
        .overlayPreferenceValue(PaneControlsKey.self, alignment: .bottom) { controls in
            MinimizedPaneBar(tab: tab, customControls: controls.byPane)
        }
        .transformPreference(PaneControlsKey.self) { $0 = PaneControlsContent() }
        .onChange(of: tab.visibleLayout) { droppedLayout = nil }
        // The controller measures against this to decide whether another pane fits.
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
            Task { controller.panesSize = size }
        }
    }

    // MARK: - The grid

    /// The resting panes, placed by their projected cells.
    private func paneGrid(
        _ projection: PaneGridProjection, geometry: PaneGeometry,
        bounds: CGRect, zoomedPaneID: Pane.ID?
    ) -> some View {
        ExyteGrid.Grid(tracks: projection.tracks, spacing: 0) {
            // A zoomed pane leaves the grid but keeps its cells empty, so the hidden panes
            // hold their resting places while they fade.
            ForEach(tab.panes.filter { projection.items[$0.id] != nil && $0.id != zoomedPaneID }) { pane in
                let item = projection.items[pane.id] ?? PaneGridProjection.Item(
                    column: 0, row: 0, columnSpan: 1, rowSpan: 1
                )
                let isHidden = zoomedPaneID != nil
                let frame = geometry.panes[pane.id] ?? .zero
                cell(for: pane, bounds: bounds)
                    .animation(zoomFade(isHidden: isHidden)) { $0.opacity(isHidden ? 0 : 1) }
                    .allowsHitTesting(!isHidden)
                    .accessibilityHidden(isHidden)
                    .transition(PaneReveal(frame: frame, edge: PaneReveal.outerEdge(of: frame, in: bounds)))
                    .gridStart(column: item.column, row: item.row)
                    .gridSpan(column: item.columnSpan, row: item.rowSpan)
            }
        }
        .gridContentMode(.fill)
        .gridAnimation(controller.preferences.animation)
    }

    /// The dragged or zoomed pane, above the grid at an explicit frame.
    private func elevated(
        _ pane: Pane, geometry: PaneGeometry, bounds: CGRect, zoomedPaneID: Pane.ID?
    ) -> some View {
        let isLifted = drag?.paneID == pane.id
        let frame = isLifted ? geometry.panes[pane.id] ?? .zero : bounds
        let isTopLeading = isLifted ? tab.visibleLayout.paneIDs.first == pane.id : true
        let scale: CGFloat = isLifted ? 2.0 / 3.0 : 1

        return cell(for: pane, bounds: bounds, isTopLeading: isTopLeading)
            .frame(width: frame.width * scale, height: frame.height * scale)
            .offset(x: frame.minX, y: frame.minY)
            .zIndex(isLifted ? 4 : 1)
            .transaction { if isLifted { $0.animation = nil } }
    }

    private func cell(for pane: Pane, bounds: CGRect, isTopLeading: Bool? = nil) -> some View {
        PaneCellView(
            pane: pane, namespace: glassNamespace, tab: tab,
            isTopLeading: isTopLeading ?? (tab.visibleLayout.paneIDs.first == pane.id),
            drag: $drag
        ) {
            drop(in: bounds)
        }
    }

    /// Everything but the lifted pane: the grid can only tile frames that don't overlap.
    private func tiled(_ geometry: PaneGeometry, excluding paneID: Pane.ID?) -> PaneGeometry {
        guard let paneID, drag != nil else { return geometry }
        var tiled = geometry
        tiled.panes[paneID] = nil
        return tiled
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

    // MARK: - Dragging panes

    private func drop(in bounds: CGRect) {
        guard let drag else { return }
        // A fast release can run the gesture closure from before the first preview.
        let lifted = tab.visibleLayout.geometry(in: bounds, gap: PaneTheme.gap, lifting: drag)
        let target = PaneDragPreview.target(for: drag, in: lifted)
        // Publish the new layout before removing the live preview.
        switch target {
        case let .pane(other, zone):
            controller.movePane(drag.paneID, onto: other, zone: zone)
            if let saved = controller.selectedTab, saved.id == tab.id, saved.visibleLayout != tab.visibleLayout {
                droppedLayout = saved.visibleLayout
            }
        case .newTab:
            controller.movePaneToNewTab(drag.paneID)
        case nil:
            break
        }
        self.drag = nil
    }
}

// MARK: - Tracks

extension PaneGridProjection {
    /// The measured column widths as a grid template: fractions proportional to the points.
    var tracks: [GridTrack] {
        columnWidths.map { .fr(max($0, 0.001)) }
    }
}
