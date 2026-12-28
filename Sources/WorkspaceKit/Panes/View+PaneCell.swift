//
//  View+PaneCell.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// One pane in the layout: its glass surface, its header, and its content.
///
/// - Clicking anywhere in the pane focuses it. With "focus follows pointer" on, so does
///   moving the pointer over it.
/// - Spreading two fingers over the pane zooms it, and pinching restores the layout.
/// - The header follows the "Pane headers" preference: a strip of its own, a strip that
///   floats over the content on hover, or nothing.
public struct PaneCellView: View {
    let pane: Pane
    let namespace: Namespace.ID
    let tab: WorkspaceTab
    /// True while the pane sits at the very top-leading of the layout, or fills it zoomed.
    let isTopLeading: Bool
    /// The drag in progress, shared with ``PanesView``.
    @Binding var drag: PaneDrag?
    /// Called when a drag by this pane's header ends.
    let onDragEnded: () -> Void

    @Environment(WorkspaceController.self) private var controller
    @Environment(WorkspacePreferences.self) private var preferences
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.ignoresSafeArea) private var ignoresSafeArea
    @Environment(\.appearsActive) private var appearsActive
    //@Environment(\.toolbarHeight) private var toolbarHeight
    @State private var isHovered = false
    /// The scheme read from the content right behind the header. `nil` before the first
    /// reading; the system scheme stands in then.
    @State private var contentScheme: ColorScheme?
    /// The title the pane's content supplied with `paneTitle`, if any.
    @State private var paneTitle: PaneTitle?
    /// True while a control's popover is open. The pointer then sits in the popover's
    /// own window, so the pane reads as unhovered; this keeps the header and its
    /// controls — the popover's anchor — on screen until a click elsewhere closes it.
    @State private var keepsControlsForPopover = false
    @Environment(\.colorScheme) private var colorScheme

    /// What the whole header wears: its blur, its title and its controls.
    private var headerScheme: ColorScheme { contentScheme ?? colorScheme }

    private var isFocused: Bool { tab.focusedPaneID == pane.id }
    private var isDragging: Bool { drag?.paneID == pane.id }
    private var showHeaders: Bool {
        let headers = preferences.headerVisibility
        switch headers {
        case .always:
            return true
        case .onHover:
            return isHovered || isFocused || isDragging || keepsControlsForPopover
        case .hidden:
            return false
        }
    }

    public var body: some View {

        PaneSurfaceView(isFocused: isFocused, contentOpacity: contentOpacity, namespace: namespace) {
            PaneContentView(pane: pane)
                .environment(\.dynamicBackgroundScheme, headerScheme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    PaneHeaderSchemeReader(bandHeight: PaneTheme.headerHeight, isHeaderShown: showHeaders) { scheme in
                        withAnimation(PaneTheme.headerSchemeAnimation) { contentScheme = scheme }
                    }
                    .accessibilityHidden(true)
                }
        }
        .overlayPreferenceValue(PaneControlsKey.self) { paneControls in
            // Kept while dragging, since the drag belongs to the header.
            ZStack(alignment: .top) {
                if showHeaders {
                    headerBackdrop
                        .transition(.opacity)
                    header(paneTitle, controls: paneControls.view)
                        .transition(
                            reduceMotion
                                ? .opacity
                                : .move(edge: .top)
                                      .combined(with: .opacity)
                                      .animation(.bouncy))
                }
            }
            // Clipped at the pane's top edge, so the header slides in from under it, with
            // room below the strip for the controls' split flyout to show in full.
            .frame(height: PaneTheme.headerHeight + PaneControlTheme.flyoutRoom, alignment: .top)
            .clipped()
            .frame(minHeight: 0, maxHeight: .infinity, alignment: .top)
        }
        // The title is equatable, so it's kept in state; the controls are a view, so the
        // overlay above reads them straight from the preference.
        .onPreferenceChange(PaneTitleKey.self) { paneTitle = $0 }
        .transformPreference(PaneTitleKey.self) { $0 = nil }
        // Filed under the pane's ID on the way up, so the minimized bar can show them too.
        .transformPreference(PaneControlsKey.self) { content in
            content = PaneControlsContent(byPane: content.view.map { [pane.id: $0] } ?? [:])
        }
        .onPreferenceChange(PanePopoverPresentedKey.self) { keepsControlsForPopover = $0 }
        // Contained here: each pane keeps its own controls up, not its neighbours'.
        .transformPreference(PanePopoverPresentedKey.self) { $0 = false }
        .background(isDragging ? PaneTheme.liftBackground : Color.clear, in: PaneTheme.shape)
        .shadow(
            color: isDragging ? PaneTheme.liftShadow : .clear,
            radius: PaneTheme.liftShadowRadius,
            y: PaneTheme.liftShadowOffset
        )
        .contentShape(PaneTheme.shape)
        .onHover { hovering in
            withAnimation(PaneTheme.hoverAnimation) { isHovered = hovering }
            if hovering, drag == nil, preferences.focusFollowsPointer {
                controller.focusPane(pane.id, isDeliberate: false)
            }
        }
        // Simultaneous, so clicking a header button also focuses its pane.
        .simultaneousGesture(TapGesture().onEnded { controller.focusPane(pane.id) })
        .simultaneousGesture(zoomGesture, isEnabled: tab.canZoom)
        .contextMenu { PaneMenu(pane: pane, tab: tab) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("workspace.pane.\(pane.id)")
        .accessibilityValue(isFocused ? "focused" : "unfocused")
        .accessibilityAddTraits(isFocused ? .isSelected : [])
    }

    /// Fades the content of a pane without focus on an opaque surface, so the pane never
    /// reads as see-through. The surface itself keeps its full color.
    private var contentOpacity: Double {
        guard preferences.fadesInactivePanes, !isFocused, !isHovered else { return 1 }
        return PaneTheme.contentOpacity(isFocused: false, windowIsActive: appearsActive)
    }

    private func header(_ paneTitle: PaneTitle?, controls: AnyView?) -> some View {
        PaneHeaderView(
            pane: pane,
            paneTitle: paneTitle,
            tab: tab,
            isTopLeading: isTopLeading,
            showsControls: isFocused || isDragging || isHovered || keepsControlsForPopover,
            lowersHeader: preferences.headerVisibility == .always && isHovered && !reduceMotion,
            customControls: controls,
            drag: $drag,
            onDragEnded: onDragEnded
        )
        .environment(\.dynamicBackgroundScheme, headerScheme)
        .environment(\.colorScheme, headerScheme)
        .environment(\.popoverColorScheme, colorScheme)
    }

    /// The blur under the header, dark over dark content and light over light content,
    /// whatever the app's own appearance is.
    private var headerBackdrop: some View {
        PaneHeaderBackdrop(scheme: headerScheme)
            // A new view for each scheme, so one look fades into the other.
            .id(headerScheme)
            .transition(.opacity)
            .frame(height: PaneTheme.headerBackdropHeight)
            .clipShape(floatingHeaderShape)
    }

    /// A floating header rounds its top corners with the pane and keeps its bottom ones square.
    private var floatingHeaderShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: PaneTheme.cornerRadius,
            topTrailingRadius: PaneTheme.cornerRadius,
            style: .continuous
        )
    }

    /// Spread to zoom, pinch to restore. A pinch that barely moves does nothing.
    private var zoomGesture: some Gesture {
        MagnifyGesture()
            .onEnded { value in
                let isZoomed = tab.zoomedPaneID == pane.id
                if value.magnification > 1.15, !isZoomed {
                    controller.toggleZoom(pane.id)
                } else if value.magnification < 0.87, isZoomed {
                    controller.toggleZoom(pane.id)
                }
            }
    }
}
