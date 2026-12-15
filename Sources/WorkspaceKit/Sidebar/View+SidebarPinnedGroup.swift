//
//  View+SidebarPinnedGroup.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import Boutique
import WorkspaceCore
import SwiftUI

/// The sidebar's first section: Pinned, with the workspace's pinned tabs under it
/// (``SidebarPinnedRowView``). The cards scroll horizontally inside the group.
///
/// - It is only there while a tab is pinned.
/// - Its header (``SidebarGroupHeaderView``) is bright while a pinned tab is the one on
///   show, and folds the section down to its name. Whether it is folded is saved.
struct SidebarPinnedGroupView: View {
    let tabs: [WorkspaceTab]
    let selectedTabID: WorkspaceTab.ID

    @Environment(WorkspaceController.self) private var controller
    @Environment(WorkspacePreferences.self) private var preferences

    private var isCollapsed: Bool { preferences.isPinnedSectionCollapsed }

    private var shape: some Shape {
        RoundedRectangle(cornerRadius: SidebarTheme.rowCornerRadius, style: .circular)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SidebarTheme.rowSpacing) {
            SidebarGroupHeaderView(
                title: "Pinned",
                icon: .pinned,
                isHighlighted: tabs.contains { $0.id == selectedTabID },
                isCollapsed: isCollapsed,
                onToggle: toggleCollapsed
            ) {
                EmptyView()
            }
            if !isCollapsed {
                ScrollViewReader { reader in
                    ScrollView(.horizontal) {
                        HStack(spacing: SidebarTheme.pinnedSpacing) {
                            ForEach(tabs) { tab in
                                SidebarPinnedRowView(tab: tab, isSelected: tab.id == selectedTabID)
                                    .id(tab.id)
                            }
                        }
                        .padding(.horizontal, SidebarTheme.pinnedSpacing)
                    }
                    .scrollIndicators(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
                    .onChange(of: selectedTabID, initial: true) { _, id in
                        if tabs.contains(where: { $0.id == id }) { reader.scrollTo(id) }
                    }
                }
                .padding(.bottom, SidebarTheme.pinnedSpacing)
                // No animation of its own: the fold follows `toggleCollapsed`'s
                // transaction, which is off under Reduce Motion.
                .transition(.move(edge: .top).combined(with: .opacity))
                .contentShape(.rect)
                .clipShape(shape)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Pinned")
        .background(.bar, in: shape)
        .clipShape(shape)
    }

    private func toggleCollapsed() {
        withAnimation(controller.preferences.animation) {
            preferences.$isPinnedSectionCollapsed.toggle()
        }
    }
}
