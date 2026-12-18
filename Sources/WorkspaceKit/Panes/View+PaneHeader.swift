//
//  View+PaneHeader.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import AppKit
import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// The strip along a pane's top edge: its icon, its title with its description under it, and
/// its buttons while the pointer is over the pane.
///
/// - Dragging the header picks the pane up, to drop it on a side of another pane, in another
///   pane's place, or on the tab bar for a tab of its own.
/// - A pane without an icon of its own shows the default one, which turns into a window with
///   a pointer while the pointer is on the header and the pane can be picked up.
struct PaneHeaderView: View {
    let pane: Pane
    let tab: WorkspaceTab
    /// True while the pointer is over the pane, or the pane is being dragged.
    let showsControls: Bool
    /// Moves the entire row together while keeping the drag area fixed.
    let lowersHeader: Bool
    /// The drag in progress, shared with ``PanesView``, which draws where it would land.
    @Binding var drag: PaneDrag?
    /// Called when a drag by this header ends, so ``PanesView`` can drop the pane.
    let onDragEnded: () -> Void

    /// True while the pointer is on the header, which is the pane's drag area.
    @State private var isPointerOnHeader = false

    @GestureState private var gestureActive = false
    /// Remains installed until mouse-up so Escape cannot restart the same drag.
    @State private var escapeMonitor: Any?
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        HStack(spacing: PaneTheme.headerTitleSpacing) {
            HStack(spacing: PaneTheme.headerTitleSpacing) {
                PaneIconView(icon: icon)
                    .foregroundStyle(isPointerOnHeader || isDragging ? .primary : .secondary)
                VStack(alignment: .leading, spacing: 0) {
                    Text(pane.title)
                        .font(.body)
                        .fontWeight(.semibold)
                        .lineLimit(1)
                    if let description = pane.description {
                        Text(description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
                .padding(.horizontal, PaneTheme.headerTitleSpacing * 1.3)
                .padding(.vertical, PaneTheme.headerTitleSpacing / 2)
                .glassEffect(isPointerOnHeader ? .regular.interactive() : .identity, in: .buttonBorder)
                .onHover { isPointerOnHeader = $0 }
                .contentShape(.interaction, Rectangle())
                .gesture(moveGesture, isEnabled: tab.canMovePanes)
                .pointerStyle(pointerStyle)

            .onHover { isPointerOnHeader = $0 }
            .contentShape(.interaction, Rectangle())
            .gesture(moveGesture, isEnabled: tab.canMovePanes)
            .pointerStyle(pointerStyle)

                Spacer(minLength: 0)
            
            PaneControlsView(pane: pane, tab: tab)
        }
        .padding(.horizontal, PaneTheme.headerInset * 0.5)
        .padding(.vertical, PaneTheme.headerInset)
        .frame(height: PaneTheme.headerHeight)
        .onChange(of: gestureActive) { _, active in
            if !active { finishGesture() }
        }
        .onChange(of: appearsActive) { _, active in
            if !active, isDragging { drag = nil }
        }
        .onDisappear { finishGesture() }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("workspace.header.\(pane.id)")
        .accessibilityLabel(pane.title)
        .accessibilityValue(pane.description ?? "")
    }

    private var isDragging: Bool { drag?.paneID == pane.id }

    /// The pane's own icon, or the default one, which shows the header can be dragged.
    private var icon: Icon {
        if let icon = pane.icon { return icon }
        return (isPointerOnHeader || isDragging) && tab.canMovePanes
            ? Pane.dragIcon : Pane.defaultIcon
    }

    /// An open hand over a header that can be picked up, a closed one while it is.
    private var pointerStyle: PointerStyle? {
        guard tab.canMovePanes else { return nil }
        return drag == nil ? .grabIdle : .grabActive
    }

    /// Reports the pointer in the panes' coordinate space, where drop targets are worked out.
    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: PaneTheme.dragThreshold, coordinateSpace: .named(PaneDrag.space))
        .updating($gestureActive) { _, active, _ in active = true }
            .onChanged { value in
            if escapeMonitor == nil {
                escapeMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                    guard event.charactersIgnoringModifiers == "\u{1b}" else { return event }
                    MainActor.assumeIsolated { drag = nil }
                    return nil
                }
            } else if !isDragging {
                return
            }
            drag = PaneDrag(
                paneID: pane.id, startLocation: value.startLocation, location: value.location)
            }
            .onEnded { _ in
            if isDragging { onDragEnded() }
            finishGesture()
            }
    }

    /// SwiftUI resets gesture state even when the system skips onEnded.
    private func finishGesture() {
        if let escapeMonitor { NSEvent.removeMonitor(escapeMonitor) }
        escapeMonitor = nil
        if isDragging { drag = nil }
    }
}
