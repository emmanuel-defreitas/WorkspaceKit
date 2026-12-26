//
//  View+SidebarRow.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import WorkspaceUI
import WorkspaceCore
import SwiftUI
import TabBarKit

/// One pane in the sidebar, drawn like a row of Rex's sidebar: the pane's icon on a small
/// chip, its title, and its description after it in a dimmer color.
///
/// The row of the pane on show carries a rounded fill; the others get a fainter one under
/// the pointer. It behaves as a tab does (``TabItemView``):
///
/// - Clicking the row goes to its pane.
/// - Double-clicking the title turns it into a field (``SidebarRowTitleView``); Return
///   renames the pane.
/// - A close button shows while the pointer is over the row.
/// - Going to a pane plays the selecting cue, and closing one the closing cue.
/// - Resting the pointer on the chip opens the pane's quick view
///   (``SidebarQuickViewFlyout``) beside the sidebar. The pane on show gets none: it's
///   already on screen.
struct SidebarRowView: View {
    @Environment(\.workspaceIcons) private var icons

    /// The coordinate space the title reports its frame in.
    nonisolated static let space = "sidebarRow"

    let pane: Pane
    let place: PanePlace
    let isSelected: Bool

    @Environment(WorkspaceController.self) private var controller
    @Environment(SidebarStore.self) private var store

    @State private var isHovered = false
    /// The title's frame in the row, which is where a double-click renames.
    @State private var titleFrame: CGRect = .zero
    /// The row's frame in the workspace, which is where its quick view opens.
    @State private var rowFrame: CGRect = .zero

    private var isEditing: Bool { store.editingPaneID == pane.id }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: SidebarTheme.rowCornerRadius, style: .circular)

        HStack(spacing: SidebarTheme.chipTitleSpacing) {
            chip
                .onHover(perform: chipHovered)
            SidebarRowTitleView(
                title: pane.title,
                isSelected: isSelected,
                isEditing: isEditing,
                onFrameChange: { titleFrame = $0 },
                onCommit: { name in
                    controller.renamePane(at: place, to: name)
                    store.editingPaneID = nil
                },
                onCancel: { if isEditing { store.editingPaneID = nil } }
            )
            .layoutPriority(1)
            if !isEditing, let description = pane.description {
                Text(description)
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .padding(.horizontal, SidebarTheme.rowInset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: SidebarTheme.rowHeight)
        .background(SidebarTheme.rowFill(isSelected: isSelected, isHovered: isHovered), in: shape)
        .glassEffect(isSelected ? .regular.interactive() : .identity, in: shape)
        .overlay(alignment: .trailing) {
            if isHovered, !isEditing {
                closeButton
                    .padding(.trailing, SidebarTheme.closeButtonInset)
                    .transition(.opacity)
            }
        }
        .contentShape(.rect)
        .coordinateSpace(.named(Self.space))
        .onTapGesture(coordinateSpace: .named(Self.space), perform: clicked)
        .onHover { isHovered = $0 }
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(WorkspaceView.space))
        } action: { frame in
            rowFrame = frame
        }
        .onDisappear { chipHovered(false) }
        .animation(PaneTheme.hoverAnimation, value: isHovered)
        .contextMenu {
            Group {
                Button(.renamePane) { store.editingPaneID = pane.id }
                Divider()
                Button(.closePane, role: .destructive) { controller.closePane(at: place) }
            }
            .labelStyle(.titleAndIcon)
        }
        .help(pane.description ?? "")
        // The field has to stay reachable on its own while the pane is renamed.
        .accessibilityElement(children: isEditing ? .contain : .combine)
        .accessibilityLabel(pane.title)
        .accessibilityIdentifier("workspace.sidebar.\(pane.id)")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { controller.showPane(at: place) }
        .pointerStyle(.link)
    }

    // MARK: - Clicks

    /// The first click goes to the pane. The second click of a double-click that landed on
    /// the title renames it, as on a tab.
    private func clicked(at location: CGPoint) {
        guard !isEditing else { return }
        let hitArea = titleFrame.insetBy(dx: -TabTheme.titleHitOutset, dy: -TabTheme.titleHitOutset)
        if NSApp.currentEvent?.clickCount == 2, hitArea.contains(location) {
            store.editingPaneID = pane.id
        } else {
            if !isSelected { ActionSound.select.play() }
            controller.showPane(at: place)
        }
    }

    private func chipHovered(_ hovering: Bool) {
        if hovering, !isSelected {
            store.hover = SidebarStore.Hover(place: place, rowFrame: rowFrame)
        } else if store.hover?.place == place {
            store.hover = nil
        }
    }

    // MARK: - Parts

    /// The small rounded card the icon sits on.
    private var chip: some View {
        let shape = RoundedRectangle(cornerRadius: SidebarTheme.chipCornerRadius, style: .continuous)

        return PaneIconView(icon: pane.displayIcon, side: SidebarTheme.chipIconSide)
            .foregroundStyle(SidebarTheme.chipIcon(isSelected: isSelected, isHovered: isHovered))
            .frame(width: SidebarTheme.chipSide, height: SidebarTheme.chipSide)
            .background(SidebarTheme.chipFill(isSelected: isSelected), in: shape)
            .overlay { shape.strokeBorder(SidebarTheme.chipStroke, lineWidth: 0.5).opacity(isSelected || isHovered ? 0 : 1) }
    }

    private var closeButton: some View {
        Button {
            WorkspaceAction.closePane.sound.play()
            controller.closePane(at: place)
        } label: {
            IconView(icon: icons.resolve(.close), side: SidebarTheme.closeIconSide, isBold: true)
        }
        .accessibilityLabel("Close Pane")
        .frame(width: SidebarTheme.closeButtonSide, height: SidebarTheme.closeButtonSide)
        .buttonBorderShape(.circle)
        .buttonStyle(.accessoryBar)
        .pointerStyle(.link)
        .help("Close Pane")
    }
}
