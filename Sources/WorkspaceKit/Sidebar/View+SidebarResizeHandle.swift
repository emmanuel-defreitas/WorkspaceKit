//
//  View+SidebarResizeHandle.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Boutique
import WorkspaceCore
import SwiftUI

/// The drag area along the sidebar's trailing edge. Dragging it changes the sidebar's width;
/// double-clicking it puts the default width back.
struct SidebarResizeHandle: View {
    @Environment(WorkspacePreferences.self) private var preferences

    @State private var isHovered = false
    /// The sidebar's width when the drag began; drags move it by their translation.
    @State private var dragStartWidth: Double?
    /// The width shown while dragging. It's saved once, when the drag ends.
    @Binding var liveWidth: Double?

    var body: some View {
        let isActive = isHovered || dragStartWidth != nil

        Capsule()
            .fill(PaneTheme.dividerHighlight)
            .frame(width: 2)
            .padding(.vertical, PaneTheme.cornerRadius)
            .opacity(isActive ? 1 : 0)
            .animation(PaneTheme.hoverAnimation, value: isActive)
            .frame(width: SidebarTheme.handleThickness)
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .pointerStyle(.columnResize)
            .onHover { isHovered = $0 }
            .gesture(
                // Global space, because the handle itself moves while it's dragged.
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { value in
                        let start = dragStartWidth ?? preferences.sidebarWidth
                        dragStartWidth = start
                        liveWidth = SidebarTheme.clampedWidth(start + value.translation.width)
                    }
                    .onEnded { _ in
                        if let liveWidth { preferences.$sidebarWidth.set(liveWidth) }
                        dragStartWidth = nil
                        liveWidth = nil
                    }
            )
            .onTapGesture(count: 2) {
                withAnimation(preferences.animation) { preferences.$sidebarWidth.reset() }
            }
            .accessibilityElement()
            .accessibilityLabel("Sidebar width")
            .accessibilityValue("\(Int(preferences.sidebarWidth)) points")
            .accessibilityAdjustableAction { direction in
                let width = preferences.sidebarWidth + (direction == .increment ? 20 : -20)
                preferences.$sidebarWidth.set(SidebarTheme.clampedWidth(width))
            }
    }
}
