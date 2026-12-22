//
//  View+TabMenu.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import WorkspaceCore
import SwiftUI

/// A tab's context menu: a new tab, renaming, pinning, moving the tab to another workspace,
/// closing.
///
/// - Rename is left out where there is no title to edit, as on the pinned tabs' chip.
/// - "Move to" lists every other workspace, and always offers a new one.
/// - Its items are drawn from the app's actions (`WorkspaceAction`), sound included.
public struct TabMenu: View {
    /// Creates commands for a tab, including rename when the host provides a handler.
    public init(tab: WorkspaceTab, onRename: (() -> Void)? = nil) { self.tab = tab; self.onRename = onRename }

    /// The tab targeted by the menu, which may differ from the selected tab.
    public let tab: WorkspaceTab
    /// Called when Rename is chosen, so the title can be put into edit mode. `nil` leaves
    /// Rename out.
    public let onRename: (() -> Void)?

    @Environment(WorkspaceController.self) private var controller

    public var body: some View {
        Group {
            Button(.newTab) { controller.newTab() }

            Divider()

            if let onRename {
                Button(.renameTab) { onRename() }
            }
            Button(.pin(tab)) { controller.togglePinned(tab.id) }
                .disabled(!controller.canTogglePinned(tab))

            Menu("Move to", icon: .moveToWorkspace) {
                ForEach(controller.collection.otherWorkspaces) { workspace in
                    Button(workspace.name, icon: .workspace, sound: .navigate) {
                        controller.moveTab(tab.id, toWorkspace: workspace.id)
                    }
                }
                if !controller.collection.otherWorkspaces.isEmpty {
                    Divider()
                }
                Button(.newWorkspace) {
                    controller.moveTabToNewWorkspace(tab.id)
                }
            }

            Divider()

            Button(.closeTab, role: .destructive) { controller.closeTab(tab.id) }
            Button(.closeOtherTabs) { controller.closeOtherTabs(keeping: tab.id) }
                .disabled(controller.unpinnedTabs.count(where: { $0.id != tab.id }) == 0)
        }
        .labelStyle(.titleAndIcon)
    }
}
