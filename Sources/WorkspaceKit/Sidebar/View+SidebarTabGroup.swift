//
//  View+SidebarTabGroup.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import ActionKit
import WorkspaceCore
import SwiftUI

/// One tab in the sidebar: the tab's name, and its panes under it in reading order
/// (``SidebarRowView``).
///
/// - The header (``SidebarGroupHeaderView``) is bright while its tab is the one on show. It
///   folds the section down to its name, and opens it again.
/// - The header's context menu pins the tab, which moves it to ``SidebarPinnedGroupView``.
struct SidebarTabGroupView: View {
    let tab: WorkspaceTab
    let workspace: Workspace
    /// True when the tab's workspace is the one the window is showing.
    let isWorkspaceShowing: Bool

    @Environment(WorkspaceController.self) private var controller
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive

    private var isTabShowing: Bool { isWorkspaceShowing && tab.id == workspace.selectedTabID }
    private var contentShape: some Shape {
        RoundedRectangle(cornerRadius: SidebarTheme.rowCornerRadius, style: .circular)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            header
            ZStack {
                if !tab.isCollapsed {
                    rows
                        .padding(.leading, SidebarTheme.contentInset)
                        // No animation of its own: the fold follows the controller's
                        // transaction, which is off under Reduce Motion.
                        .transition(
                            .move(edge: .top).combined(with: .blurReplace).combined(with: .opacity)
                                .animation(.bouncy))
                }
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
            .clipShape(contentShape)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(tab.title)
    }

    // MARK: - Header
    private var header: some View {
        SidebarGroupHeaderView(
            title: tab.title,
            icon: .tab,
            isHighlighted: isTabShowing,
            isCollapsed: tab.isCollapsed
        ) {
            controller.toggleCollapsed(tab.id, of: workspace.id)
        } menuItems: {
            Button(.pinTab) { controller.togglePinned(tab.id) }
                .disabled(!controller.canPinTab)
            Divider()
        }
    }

    // MARK: - Rows
    private var rows: some View {
        VStack(alignment: .leading, spacing: SidebarTheme.rowSpacing) {
            ForEach(tab.orderedPanes) { pane in
                SidebarRowView(
                    pane: pane,
                    place: PanePlace(workspaceID: workspace.id, tabID: tab.id, paneID: pane.id),
                    isSelected: isTabShowing && pane.id == tab.focusedPaneID
                )
            }
        }
    }
}
