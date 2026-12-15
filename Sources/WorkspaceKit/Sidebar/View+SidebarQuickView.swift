//
//  View+SidebarQuickView.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import ActionKit
import WorkspaceCore
import SwiftUI
import TabBarKit

/// A quick look at a pane without going to it: a glass panel, in the style of
/// ``TabQuickView``, holding the pane's name and a miniature of what it shows.
///
/// The miniature is the pane's own content (``PaneContentView``) laid out at a pane's size
/// and scaled down, so it stays current. Clicking it goes to the pane.
struct SidebarQuickView: View {
    let pane: Pane
    /// Called when the miniature is clicked.
    let onSelect: () -> Void

    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TabQuickViewTheme.cornerRadius, style: .continuous)
        let paneShape = RoundedRectangle(cornerRadius: TabQuickViewTheme.paneCornerRadius, style: .continuous)
        let source = SidebarTheme.previewSourceSize
        let size = SidebarTheme.previewSize

        Button {
            ActionSound.select.play()
            onSelect()
        } label: {
            VStack(alignment: .leading, spacing: SidebarTheme.previewSpacing) {
                Label(pane: pane)
                    .font(.caption)
                    .fontWeight(.medium)
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .frame(height: SidebarTheme.previewHeaderHeight)

                PaneContentView(pane: pane)
                    .frame(width: source.width, height: source.height)
                    .scaleEffect(size.width / source.width)
                    .frame(width: size.width, height: size.height)
                    .background(TabQuickViewTheme.paneFill(isFocused: false, isHovered: isHovered), in: paneShape)
                    .overlay { paneShape.strokeBorder(TabQuickViewTheme.paneStroke, lineWidth: 0.5) }
                    .clipShape(paneShape)
            }
            .padding(TabQuickViewTheme.inset)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .pointerStyle(.link)
        .glassEffect(.regular, in: shape)
        .onHover { isHovered = $0 }
        .animation(TabTheme.hoverAnimation, value: isHovered)
        .accessibilityLabel("Show \(pane.title)")
    }
}
