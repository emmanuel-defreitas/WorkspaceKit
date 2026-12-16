//
//  View+SidebarPinnedRow.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import ActionKit
import WorkspaceUI
import WorkspaceCore
import SwiftUI
import TabBarKit

/// One pinned tab in the sidebar: the tab's badge (``TabBadgeView``) and its name. It
/// behaves as a pane's row does (``SidebarRowView``):
///
/// - Clicking the row shows its tab, and plays the navigating cue.
/// - Double-clicking the name turns it into a field (``SidebarRowTitleView``); Return
///   renames the tab.
/// - An unpin button shows while the pointer is over the row.
/// - Its context menu is the tab's (``TabMenu``).
struct SidebarPinnedRowView: View {
    @Environment(\.workspaceIcons) private var icons

    let tab: WorkspaceTab
    let isSelected: Bool

    @Environment(WorkspaceController.self) private var controller
    @Environment(SidebarStore.self) private var store

    @State private var isHovered = false
    /// The name's frame in the row, which is where a double-click renames.
    @State private var titleFrame: CGRect = .zero

    private var isEditing: Bool { store.editingTabID == tab.id }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: SidebarTheme.rowCornerRadius, style: .circular)

        VStack(spacing: SidebarTheme.chipTitleSpacing) {
            badge
            SidebarRowTitleView(
                title: tab.title,
                isSelected: isSelected,
                isEditing: isEditing,
                onFrameChange: { titleFrame = $0 },
                onCommit: { name in
                    controller.renameTab(tab.id, to: name)
                    store.editingTabID = nil
                },
                onCancel: { if isEditing { store.editingTabID = nil } }
            )
        }
        .font(.system(size: SidebarTheme.pinnedTitleSize))
        .multilineTextAlignment(.center)
        .lineLimit(SidebarTheme.pinnedTitleLines)
        .padding(.horizontal, SidebarTheme.rowInset)
        .frame(width: SidebarTheme.pinnedCardWidth(for: tab.title), height: SidebarTheme.pinnedCardSize.height)
        .background(.primary.opacity(SidebarTheme.pinnedCardOpacity), in: shape)
        .background(SidebarTheme.rowFill(isSelected: isSelected, isHovered: isHovered), in: shape)
        .glassEffect(isSelected ? .regular : .identity, in: shape)
        .overlay(alignment: .topTrailing) {
            if isHovered, !isEditing {
                unpinButton
                    .padding(SidebarTheme.closeButtonInset)
                    .transition(.opacity)
            }
        }
        .contentShape(.rect)
        .coordinateSpace(.named(SidebarRowView.space))
        .onTapGesture(coordinateSpace: .named(SidebarRowView.space), perform: clicked)
        .onHover { isHovered = $0 }
        .animation(PaneTheme.hoverAnimation, value: isHovered)
        .contextMenu { TabMenu(tab: tab) { store.editingTabID = tab.id } }
        .help(tab.summary ?? "")
        // The field has to stay reachable on its own while the tab is renamed.
        .accessibilityElement(children: isEditing ? .contain : .combine)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { controller.selectTab(tab.id) }
        .pointerStyle(.link)
    }

    /// The first click shows the tab. The second click of a double-click that landed on the
    /// name renames it.
    private func clicked(at location: CGPoint) {
        guard !isEditing else { return }
        let hitArea = titleFrame.insetBy(dx: -TabTheme.titleHitOutset, dy: -TabTheme.titleHitOutset)
        if NSApp.currentEvent?.clickCount == 2, hitArea.contains(location) {
            store.editingTabID = tab.id
        } else {
            if !isSelected { ActionSound.navigate.play() }
            controller.selectTab(tab.id)
        }
    }

    // MARK: - Parts

    /// The tab's panes as a badge: the focused pane in front, the others behind it.
    private var badge: some View {
        let lead = tab.leadPane
        let others = tab.orderedPanes.filter { $0.id != lead?.id }
        return TabBadgeView(
            icons: ([lead].compactMap { $0 } + others).map { icons.resolve($0.displayIcon) },
            tint: isSelected ? .accentColor : nil,
            active: isSelected || isHovered
        )
    }

    private var unpinButton: some View {
        Button {
            WorkspaceAction.unpinTab.sound.play()
            controller.togglePinned(tab.id)
        } label: {
            IconView(icon: icons.resolve(.unpinTab), side: SidebarTheme.unpinIconSide)
        }
        .accessibilityLabel("Unpin Tab")
        .foregroundStyle(.primary)
        .frame(width: SidebarTheme.closeButtonSide, height: SidebarTheme.closeButtonSide)
        .background(.regularMaterial, in: .circle)
        .contentShape(.circle)
        .buttonBorderShape(.circle)
        .buttonStyle(.accessoryBar)
        .pointerStyle(.link)
        .help("Unpin Tab")
    }
}
