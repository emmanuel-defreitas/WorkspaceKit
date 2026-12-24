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
    /// Lays out the supplied tab using the controller and preferences from the environment.
    public init(tab: WorkspaceTab) { self.tab = tab }

    /// The selected tab whose layout, focus and zoom state determine the pane frames.
    public let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var glassNamespace
    /// The pane being dragged by its header, while it is.
    @State private var drag: PaneDrag?
    /// The controller writes synchronously, but the parent may deliver the updated
    /// tab one layout pass after the gesture ends.
    @State private var droppedLayout: PaneLayout?
    /// Ratios of the dividers being dragged, laid over the saved layout until the drag ends.
    @State private var liveRatios: [PaneSplit.ID: CGFloat] = [:]
    /// A pane that was just restored from zoom, kept above the others while it shrinks back.
    @State private var raisedPaneID: Pane.ID?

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
            // Keep minimized documents mounted at a real size so editors retain their state.
            let savedFrames = tab.minimizedPaneIDs.isEmpty ? [:] : tab.layout.geometry(in: bounds, gap: PaneTheme.gap).panes

            ZStack(alignment: .topLeading) {
                ForEach(tab.panes) { pane in
                    let isLifted = drag?.paneID == pane.id
                    let isZoomed = zoomedPaneID == pane.id
                    let minimized = tab.minimizedPaneIDs.contains(pane.id)
                    let isHidden = minimized || (zoomedPaneID != nil && !isZoomed)
                    let frame = isZoomed ? bounds : geometry.panes[pane.id] ?? savedFrames[pane.id] ?? .zero
                    let parking = minimized && !reduceMotion
                    // Keep the lifted title at its original position within the pane.
                    let isTopLeading = isLifted ? tab.visibleLayout.paneIDs.first == pane.id : frame.origin == .zero
                    let scale: CGFloat = isLifted ? 2.0 / 3.0 : 1

                    PaneCellView(
                        pane: pane, namespace: glassNamespace, tab: tab,
                        isTopLeading: isTopLeading, drag: $drag
                    ) {
                        drop(in: bounds)
                    }
                    .frame(width: frame.width * scale, height: frame.height * scale)
                    .scaleEffect(parking ? 0.1 : 1, anchor: .bottomLeading)
                    .offset(x: parking ? 24 : frame.minX, y: parking ? bounds.maxY - 24 - frame.height : frame.minY)

                    // Panes are glass, so anything left under a zooming pane shows through
                    // it. The others fade out before it has grown over them, and fade back
                    // in once it has shrunk most of the way.
                    .animation(zoomFade(isHidden: isHidden)) { $0.opacity(isHidden ? 0 : 1) }
                    .allowsHitTesting(!isHidden)
                    .disabled(minimized)
                    .accessibilityHidden(isHidden)
                    .zIndex(isLifted ? 4 : (isZoomed || raisedPaneID == pane.id ? 1 : 0))
                    .transaction { if isLifted { $0.animation = nil } }
                    .transition(PaneReveal(frame: frame, edge: PaneReveal.outerEdge(of: frame, in: bounds)))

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
        .overlay(alignment: .bottom) { MinimizedPaneBar(tab: tab) }
        .onChange(of: tab.visibleLayout) { droppedLayout = nil }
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

/// Floats above the pane content so scrolling and resizing never move the restore buttons.
struct MinimizedPaneBar: View {
    let tab: WorkspaceTab
    @Environment(WorkspaceController.self) private var controller
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !tab.minimizedPaneIDs.isEmpty {
            HStack(spacing: PaneTheme.gap) {
                ForEach(tab.panes.filter { tab.minimizedPaneIDs.contains($0.id) }) { pane in
                    Button {
                        controller.showPane(pane.id, inTab: tab.id)
                    } label: {
                        HStack(spacing: 10) {
                            PaneIconView(icon: pane.displayIcon, side: 24)
                                .foregroundStyle(Color.accentColor)
                            Text(pane.title)
                                .font(.headline)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                            Circle()
                                .fill(Color.accentColor.opacity(0.45))
                                .frame(width: 16, height: 16)
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .contentShape(PaneTheme.shape)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: PaneTheme.shape)
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                    .pointerStyle(.link)
                    .help("Restore \(pane.title)")
                    .accessibilityLabel("Restore \(pane.title)")
                    .accessibilityIdentifier("workspace.minimized.\(pane.id)")
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        }
    }
}
