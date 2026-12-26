//
//  View+PaneMenu.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import ActionKit
import WorkspaceCore
import SwiftUI

/// A pane's context menu. It offers everything the header's buttons do, and more, so panes
/// stay in reach while headers are hidden.
///
/// - A split is disabled while a new pane wouldn't fit on that side.
/// - Its items are drawn from the app's actions (``WorkspaceAction``), sound included.
struct PaneMenu: View {
    let pane: Pane
    let tab: WorkspaceTab

    @Environment(WorkspaceController.self) private var controller

    var body: some View {
        Group {
            let isZoomed = tab.zoomedPaneID == pane.id

            ForEach(PaneEdge.menuOrder, id: \.self) { edge in
                Button(.split(edge)) { controller.splitPane(pane.id, toward: edge) }
                .disabled(!controller.canSplit(pane.id, toward: edge))
            }

            Divider()

            Button("Minimize Pane", systemImage: "minus.circle") { controller.minimizePane(pane.id) }
                .disabled(!tab.canMinimize)

            Button(isZoomed ? .restoreLayout : .zoomPane) { controller.toggleZoom(pane.id) }
            .disabled(!tab.canZoom)

            Button(.balancePanes) { controller.balancePanes() }
            .disabled(!tab.canZoom || isZoomed)

            Button("Move to New Tab", icon: .moveToNewTab, sound: WorkspaceAction.movePaneToNewTab.sound) {
                controller.movePaneToNewTab(pane.id)
            }
            .disabled(tab.panes.count < 2)

            Divider()

            Button(.closePane, role: .destructive) { controller.closePane(pane.id) }
        }
        .labelStyle(.titleAndIcon)
    }
}
