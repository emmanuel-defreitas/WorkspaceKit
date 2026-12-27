//
//  View+PaneHeader.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import ActionKit
import AppKit
import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// The strip along a pane's top edge: its icon, its title with its description under it, and
/// its window-style controls at the trailing end.
///
/// - Dragging the title picks the pane up, to drop it on a side of another pane, in another
///   pane's place, or on the tab bar for a tab of its own. The title sits on glass while the
///   pointer is on it and while it's being dragged.
/// - A pane without an icon of its own shows the default one, which turns into a window with
///   a pointer while the pointer is on the header and the pane can be picked up.
/// - While the pane leads the workspace with the sidebar closed and the content under the
///   titlebar, the window's own traffic lights share the header's leading corner, so the
///   title moves to the middle for the while.
public struct PaneHeaderView: View {
    let pane: Pane
    let paneTitle: PaneTitle?
    let tab: WorkspaceTab
    /// True while the pane sits at the very top-leading of the workspace's layout.
    let isTopLeading: Bool
    /// True while the pane is focused or being dragged; the window-style controls at the
    /// trailing end stay hidden otherwise.
    let showsControls: Bool
    /// Moves the entire row together while keeping the drag area fixed.
    let lowersHeader: Bool
    /// The controls the pane's content supplied with `paneControls`, which stand in for
    /// the standard lights. `nil` keeps the standard ones.
    var customControls: AnyView? = nil
    /// The drag in progress, shared with ``PanesView``, which draws where it would land.
    @Binding var drag: PaneDrag?
    /// Called when a drag by this header ends, so ``PanesView`` can drop the pane.
    let onDragEnded: () -> Void

    /// True while the pointer is on the title, which is the pane's drag area.
    @State private var isHoveringTitle = false
    @GestureState private var gestureActive = false
    /// Remains installed until mouse-up so Escape cannot restart the same drag.
    @State private var escapeMonitor: Any?
    @Environment(\.appearsActive) private var appearsActive
    @Environment(\.dynamicBackgroundScheme) private var backgroundScheme
    @Environment(\.ignoresSafeArea) private var ignoresSafeArea
    @Environment(WorkspacePreferences.self) private var preferences
    @Environment(WorkspaceController.self) private var controller
    @Environment(\.workspaceIcons) private var icons
    @Environment(\.paneDragPreventsWindowMovement) private var preventsWindowMovement

    public var body: some View {
        HStack(spacing: PaneTheme.headerTitleSpacing) {
            if centersTitle {
                // Balances the controls at the trailing end, so the title sits in the middle.
                Spacer(minLength: 0)
                controls
                    .hidden()
                    .accessibilityHidden(true)
            }
            if showsControls {
                title
                    .foregroundStyle(adaptsToContent ? AnyShapeStyle(contentForeground) : AnyShapeStyle(.primary))
                    .padding(.horizontal, PaneTheme.headerTitleSpacing * 1.3)
                    .padding(.vertical, PaneTheme.headerTitleSpacing / 2)
                    .glassEffect(
                        isPointerOnHeader || isDragging ?
                            .clear.interactive() :
                                .identity, in: .buttonBorder
                    )
                    .contentShape(.interaction, Rectangle())
                    .gesture(moveGesture, isEnabled: tab.canMovePanes)
                    .pointerStyle(pointerStyle)
                    .onHover { isHoveringTitle = $0 }
            }
            Spacer(minLength: 0)
            // Removed, not faded: the lights' glass renders in a system layer
            // that ignores a SwiftUI opacity of zero.
            if showsControls {
                controls
                    .transition(.move(edge: .trailing)
                        .combined(with: .opacity)
                        .animation(.interpolatingSpring))
            }
        }
        .animation(PaneTheme.hoverAnimation, value: showsControls)
        .padding(.horizontal, PaneTheme.headerInset * 0.5)
        .padding(.vertical, PaneTheme.headerInset)
        .frame(height: PaneTheme.headerHeight)
        .contentShape(Rectangle())
        // The empty strip moves the window, as a toolbar would; the title's own drag
        // gesture and the controls' buttons take the pointer first.
        .gesture(WindowDragGesture())
        .background {
            if preventsWindowMovement && tab.canMovePanes {
                PaneWindowDragGuard(phase: windowDragPhase)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .onChange(of: gestureActive) { _, active in
            if !active { finishGesture() }
        }
        .onChange(of: appearsActive) { _, active in
            if !active, isDragging { drag = nil }
        }
        .onDisappear {
            isHoveringTitle = false
            finishGesture()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("workspace.header.\(pane.id)")
        .accessibilityLabel(displayTitle)
        .accessibilityValue(pane.description ?? "")
        .environment(\.isDragging, isDragging)
    }

    /// The content's own controls when it supplied some, or the standard lights.
    @ViewBuilder
    private var controls: some View {
        if let customControls {
            customControls
                .padding(PaneControlTheme.groupInsets)
                .panelControlGroup()
                .environment(\.canZoom, tab.canZoom)
                .environment(\.isZoomed, tab.zoomedPaneID == pane.id)
                .environment(\.canMinimize, tab.canMinimize)
                .environment(\.paneControlActionHandler, PaneControlActionHandler(id: pane.id) { perform($0) })
                // A custom light that keeps the zoom role inherits the standard
                // green light's popover from these options.
                .environment(\.paneWindowOptions, PaneWindowOptionsBuilder(
                    pane: pane, tab: tab, controller: controller, icons: icons
                ).options)
                .accessibilityElement(children: .contain)
        } else {
            PaneControlsView(pane: pane, tab: tab)
        }
    }

    /// Performs a standard action for a custom control, with the standard lights' sounds.
    private func perform(_ action: PaneControlAction) {
        switch action {
        case .close:
            WorkspaceAction.closePane.sound.play()
            controller.closePane(pane.id)
        case .minimize:
            controller.minimizePane(pane.id)
        case .expand:
            WorkspaceAction.zoomPane.sound.play()
            controller.toggleZoom(pane.id)
        }
    }

    private var displayTitle: String { paneTitle?.title ?? pane.title }
    /// The drag pill carries its own background, so the sampled foreground must not
    /// apply while the pointer is on the title or dragging it.
    private var adaptsToContent: Bool { paneTitle != nil && !isPointerOnHeader && !isDragging }
    /// White over a dark background, black over a light one.
    private var contentForeground: Color { backgroundScheme == .dark ? .white : .black }
    private var isPointerOnHeader: Bool { isHoveringTitle && tab.canMovePanes }
    private var isDragging: Bool { drag?.paneID == pane.id }

    private var windowDragPhase: PaneWindowDragGuard.Phase {
        guard appearsActive else { return .idle }
        if isDragging { return .dragging }
        return isHoveringTitle && drag == nil ? .hovering : .idle
    }

    /// The icon and the title with its description under it.
    private var title: some View {
        HStack(spacing: PaneTheme.headerTitleSpacing) {
            PaneIconView(icon: icon)
                .foregroundStyle(iconForeground)
            VStack(alignment: .leading, spacing: 0) {
                Text(displayTitle)
                    .font(.body)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                if let description = pane.description {
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(adaptsToContent ? AnyShapeStyle(contentForeground) : AnyShapeStyle(.secondary))
                        .lineLimit(1)
                }
            }
        }
    }

    private var iconForeground: AnyShapeStyle {
        if adaptsToContent { return AnyShapeStyle(contentForeground) }
        return AnyShapeStyle(paneTitle != nil || isPointerOnHeader || isDragging ? .primary : .secondary)
    }

    /// True while the window's traffic lights sit in this header's leading corner: the pane
    /// leads the layout, the sidebar is closed, and the content reaches under the titlebar.
    private var centersTitle: Bool {
        isTopLeading && !preferences.isSidebarVisible && ignoresSafeArea
    }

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
                } else if !isDragging { return }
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
