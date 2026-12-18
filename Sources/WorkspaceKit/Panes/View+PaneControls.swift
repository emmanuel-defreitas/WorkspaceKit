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

/// The buttons at the trailing end of a pane's header: split right, split down, zoom, close.
///
/// - A split button is disabled while a new pane wouldn't fit on that side: the tab is at its
///   limit, or a pane would end up too small (``WorkspaceController/canSplit(_:toward:)``).
/// - The split buttons draw two panes with the new one filled in: columns for Split Right,
///   rows for Split Down.
/// - Each button plays the sound of its action (``WorkspaceAction``).
struct PaneControlsView: View {
    @Environment(\.workspaceIcons) private var icons

    let pane: Pane
    let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller

    var body: some View {
        let isZoomed = tab.zoomedPaneID == pane.id

        HStack(spacing: 0) {
            if !isZoomed {
                split(.right, icon: .splitColumns, label: "Split Right")
                split(.bottom, icon: .splitRows, label: "Split Down")
            }
            if tab.canZoom {
                ButtonView(
                    icon: icons.resolve(isZoomed ? .restoreLayout : .zoomPane),
                    label: isZoomed ? "Restore Layout" : "Zoom Pane",
                    size: .mini,
                    sound: WorkspaceAction.zoomPane.sound
                ) {
                    controller.toggleZoom(pane.id)
                }
                .symbolVariant(.circle)
               // .symbolVariant(.fill)
                .symbolColorRenderingMode(.gradient)
                .symbolRenderingMode(.hierarchical)
            }
            ButtonView(
                icon: icons.resolve(.close), label: "Close Pane", iconVariant: .duotone,
                size: .mini, sound: WorkspaceAction.closePane.sound
            ) {
                controller.closePane(pane.id)
            }
            .symbolVariant(.fill)
            .symbolColorRenderingMode(.gradient)
            .symbolRenderingMode(.hierarchical)
        }
        .animation(.interactiveSpring, value: isZoomed)

    }

    /// A button that opens a pane on one side of this one.
    private func split(_ edge: PaneEdge, icon: Icon, label: String) -> some View {
        ButtonView(
            icon: icons.resolve(icon),
            label: label,
            iconVariant: .tonal,
            size: .small,
            sound: WorkspaceAction.split(edge).sound
        ) {
            controller.splitPane(pane.id, toward: edge)
        }
        .disabled(!controller.canSplit(pane.id, toward: edge))
    }
}
