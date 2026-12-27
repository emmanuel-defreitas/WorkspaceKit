//
//  View+PaneControls.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import ActionKit
import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// The window-style lights at the trailing end of a pane's header (``PaneWindowControls``).
///
/// - The yellow light moves the pane to the floating bar at the bottom of the tab.
/// - The green light opens a popover with Split Right and Split Down, the Arrange row
///   (swap left, right, up, or down), and Expand or Shrink.
/// - A split is dimmed while a new pane wouldn't fit on that side: the tab is at its limit,
///   or a pane would end up too small (``WorkspaceController/canSplit(_:toward:)``).
/// - The red light closes the pane.
/// - In the minimized bar, only the green and red lights show, without the popover.
struct PaneControlsView: View {
    @Environment(\.workspaceIcons) private var icons
    @Environment(\.paneControlPlacement) private var placement

    let pane: Pane
    let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller
    private var isZoomed: Bool { tab.zoomedPaneID == pane.id }

    var body: some View {
        if placement == .minimizedBar {
            // A parked pane has nothing to split or arrange, so the lights are plain ones.
            // The bar's action handler performs them.
            HStack(spacing: PaneControlTheme.spacing) {
                PaneControl(action: .expand)
                PaneControl(action: .close)
            }
            .padding(PaneControlTheme.groupInsets)
            .panelControlGroup()
            .accessibilityElement(children: .contain)
        } else {
            headerControls
        }
    }

    private var headerControls: some View {
        let options = PaneWindowOptionsBuilder(
            pane: pane, tab: tab, controller: controller, icons: icons
        ).options
        return PaneWindowControls(
            isZoomed: isZoomed,
            canZoom: tab.canZoom,
            splits: options.splits,
            arrangeOptions: options.arrangeOptions,
            onMinimize: tab.canMinimize ? { controller.minimizePane(pane.id) } : nil,
            onZoom: {
                WorkspaceAction.zoomPane.sound.play()
                controller.toggleZoom(pane.id)
            },
            onClose: {
                WorkspaceAction.closePane.sound.play()
                controller.closePane(pane.id)
            }
        )
        .environment(\.canZoom, tab.canZoom)
        .environment(\.isZoomed, isZoomed)
    }
}

/// Builds the split and arrange options a pane offers from its zoom light's popover,
/// shared by the standard lights and, through `\.paneWindowOptions`, by custom controls
/// that keep the zoom role.
@MainActor
struct PaneWindowOptionsBuilder {
    let pane: Pane
    let tab: WorkspaceTab
    let controller: WorkspaceController
    let icons: WorkspaceIcons

    var options: PaneWindowOptions {
        PaneWindowOptions(
            splits: [
                split(.right, icon: .splitRight),
                split(.bottom, icon: .splitDown),
            ],
            arrangeOptions: paneArrange
        )
    }

    /// The split toward one side of this pane: columns stand for right, rows for down.
    private func split(_ edge: PaneEdge, icon: Icon) -> PaneSplitOption {
        let action = WorkspaceAction.split(edge)
        return PaneSplitOption(
            icon: icons.resolve(icon),
            label: String(localized: action.title),
            isEnabled: controller.canSplit(pane.id, toward: edge)
        ) {
            action.sound.play()
            controller.splitPane(pane.id, toward: edge)
        }
    }

    /// The Arrange row this pane's popover offers: one tile per side it can swap toward,
    /// dimmed while it has no neighbour there.
    private var paneArrange: [PaneSplitOption] {
        guard tab.canMovePanes else { return [] }
        return [
            arrange(.left),
            arrange(.right),
            arrange(.top),
            arrange(.bottom),
        ]
    }

    /// Swaps the pane with its neighbour on that side, dimmed while it has none.
    private func arrange(_ edge: PaneEdge) -> PaneSplitOption {
        let hasNeighbor = tab.visibleLayout
            .neighbour(of: pane.id, toward: edge, wraps: false) != nil
        return PaneSplitOption(
            icon: swapIcon(edge),
            label: String(localized: "Swap \(edge.label)"),
            isEnabled: hasNeighbor && tab.canMovePanes
        ) {
            if let neighbour = tab.visibleLayout.neighbour(of: pane.id, toward: edge, wraps: false) {
                controller.movePane(pane.id, onto: neighbour, zone: .swap)
            }
        }
    }

    /// The swap-in glyph for one side: an arrow tile pointing out, which reads as the pane
    /// moving toward that side.
    private func swapIcon(_ edge: PaneEdge) -> Icon {
        switch edge {
        case .left: .symbol(.insetFilledLeadinghalfArrowLeadingRectangle)
        case .right: .symbol(.insetFilledTrailinghalfArrowTrailingRectangle)
            case .top: .symbol(.dockArrowUpRectangle)
            case .bottom: .symbol(.dockArrowDownRectangle)
        }
    }
}
