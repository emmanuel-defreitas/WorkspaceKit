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
/// - The green light zooms the pane and back, and offers Split Right and Split Down in a
///   flyout while the pointer rests on it. A pane alone in its tab can't zoom, so its green
///   light only offers the splits.
/// - A split is dimmed while a new pane wouldn't fit on that side: the tab is at its limit,
///   or a pane would end up too small (``WorkspaceController/canSplit(_:toward:)``).
/// - The red light closes the pane.
/// - Each light plays the sound of its action (``WorkspaceAction``).
struct PaneControlsView: View {
    @Environment(\.workspaceIcons) private var icons

    let pane: Pane
    let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller

    var body: some View {
        PaneWindowControls(
            isZoomed: tab.zoomedPaneID == pane.id,
            canZoom: tab.canZoom,
            splits: [
                split(.right, icon: .splitColumns),
                split(.bottom, icon: .splitRows),
            ],
            onZoom: {
                WorkspaceAction.zoomPane.sound.play()
                controller.toggleZoom(pane.id)
            },
            onClose: {
                WorkspaceAction.closePane.sound.play()
                controller.closePane(pane.id)
            }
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
}
