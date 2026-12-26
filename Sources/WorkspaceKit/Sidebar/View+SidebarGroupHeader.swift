//
//  View+SidebarGroupHeader.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import ActionKit
import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// The name above a section of the sidebar: a tab over its panes (``SidebarTabGroupView``),
/// or Pinned over the pinned tabs (``SidebarPinnedGroupView``).
///
/// - The header is dimmed unless it is highlighted or the pointer is on it.
/// - Clicking anywhere on it folds the section down to its name, or opens it again.
/// - An arrow at its trailing edge always says which of the two it is.
/// - Folding plays the closing cue, and opening the opening one.
/// - Its context menu folds and opens the section too, after the items handed in.
struct SidebarGroupHeaderView<MenuItems: View>: View {
    @Environment(\.workspaceIcons) private var icons

    private  let title: String
    private  let icon: Icon
    /// True for the section the window is showing something of.
    private let isHighlighted: Bool
    private var isCollapsed: Bool? = nil
    private let onToggle: () -> Void
    /// Items for the context menu, above Collapse or Expand.
    @ViewBuilder var menuItems: () -> MenuItems
    @State private var isHovered = false


    init(
        title: String,
        icon: Icon,
        isHighlighted: Bool,
        isCollapsed: Bool,
        isHovered: Bool = false,
        onToggle: @escaping () -> Void,
        @ViewBuilder menuItems: @escaping () -> MenuItems,
    ) {
        self.title = title
        self.icon = icon
        self.isHighlighted = isHighlighted
        self.isCollapsed = isCollapsed
        self.onToggle = onToggle
        self.menuItems = menuItems
        self.isHovered = isHovered
    }

    init(
        title: String,
        icon: Icon,
        isHighlighted: Bool,
        isCollapsed: Bool,
        onToggle: @escaping () -> Void,
        @ViewBuilder menuItems: @escaping () -> MenuItems,
    ) {
        self.title = title
        self.icon = icon
        self.isHighlighted = isHighlighted
        self.isCollapsed = isCollapsed
        self.onToggle = onToggle
        self.menuItems = menuItems
        self.isHovered = isHighlighted
    }

    init(title: String, icon: Icon, isHighlighted: Bool, @ViewBuilder menuItems: @escaping () -> MenuItems) {
        self.title = title
        self.icon = icon
        self.isHighlighted = isHighlighted
        self.isCollapsed = nil
        self.onToggle = { }
        self.menuItems = menuItems
    }


    private var foregroundColor: Color {
        guard let isCollapsed else { return .secondary }
       return isHighlighted || isHovered || !isCollapsed ? .primary : .secondary
    }

    /// What the context menu's toggle does next: Expand while folded, Collapse while open.
    private var buttonLabel: String {
        isCollapsed == true ? "Expand" : "Collapse"
    }

    /// The section's state, for accessibility. Empty for a header that doesn't fold.
    private var accessibilityLabel: String {
        switch isCollapsed {
        case true?: "Collapsed"
        case false?: "Expanded"
        case nil: ""
        }
    }

    private var indicator: Icon {
        isCollapsed == true ? .expand : .collapse
    }

    /// Opening a folded section plays the opening cue, and folding an open one the closing.
    private var toggleSound: ActionSound {
        isCollapsed == true ? .open : .close
    }

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: SidebarTheme.groupIconSpacing) {
                IconView(icon: icons.resolve(icon), variant: .duotone, side: SidebarTheme.groupIconSide)
                Text(title)
                    .font(.body)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                Spacer(minLength: 4)
                if let isCollapsed {
                    Image(systemName: "chevron.down")
                        .rotationEffect(.degrees(isCollapsed ? 90 : 0))
                        .fontWeight(.medium)
                        .imageScale(.small)
                }
            }
            .foregroundStyle(foregroundColor)
            .animation(SidebarTheme.hoverAnimation, value: isHovered)
            .padding(.all, SidebarTheme.rowInset / 1.5)
            .frame(maxWidth: .infinity)
            .frame(height: SidebarTheme.groupHeaderHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel(title)
        .accessibilityValue(accessibilityLabel)
        .contextMenu {
            Group {
                menuItems()
                if isCollapsed != nil {
                    Button(buttonLabel, icon: indicator, sound: sound) {
                        onToggle()
                    }
                }
            }
            .labelStyle(.titleAndIcon)
        }
        .pointerStyle(.link)
        .padding([.horizontal], SidebarTheme.rowInset / 2)
    }

    private var sound: ActionSound { toggleSound }

    private func toggle() {
        sound.play()
        onToggle()
    }
}
