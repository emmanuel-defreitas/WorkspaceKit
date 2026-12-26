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
    /// The background scheme sampled by the pane's content, used by the header's title color.
    /// `nil` while no sampler in the content has reported; the system scheme stands in then.
    @State private var sampledScheme: ColorScheme?
    /// The title the pane's content supplied with `paneTitle`, if any.
    @State private var paneTitle: PaneTitle?
    @Environment(\.colorScheme) private var colorScheme

    private var isFocused: Bool { tab.focusedPaneID == pane.id }
    private var isDragging: Bool { drag?.paneID == pane.id }
    private var showHeaders: Bool {
        let headers = preferences.headerVisibility
        switch headers {
        case .always:
            return true
        case .onHover:
            return isHovered || isFocused || isDragging
        case .hidden:
            return false
        }
    }

   public var body: some View {

        PaneSurfaceView(isFocused: isFocused, contentOpacity: contentOpacity, namespace: namespace) {
            PaneContentView(pane: pane)
                // Scroll views in the host's content blur their top edge under the
                // floating header instead of a shader pass, which can't flatten the
                // header's AppKit-backed drag guard.
                .scrollEdgeEffectStyle(.soft, for: .top)
                // The edge effect renders only under a bar with drawn content — a
                // fully clear bar is optimized away — so a pinned header publishes
                // its band as an imperceptible bar; the interactive header keeps
                // floating above it as an overlay. Content that wants to stay full
                // bleed under the header opts out with
                // .ignoresSafeArea(.container, edges: .top).
                .safeAreaBar(edge: .top) {
                    if preferences.headerVisibility == .always {
                        Color.black.opacity(0.001)
                            .frame(height: PaneTheme.headerHeight)
                            .allowsHitTesting(false)
                    }
                }
        }
        .overlayPreferenceValue(PaneControlsKey.self) { paneControls in
            // Kept while dragging, since the drag belongs to the header.
            ZStack(alignment: .top) {
                if showHeaders {
//                    headerBackdrop
//                        .transition(.opacity)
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
        .onPreferenceChange(DynamicBackgroundSchemePreferenceKey.self) { scheme in
            sampledScheme = scheme
        }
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
            showsControls: isFocused || isDragging || isHovered,
            lowersHeader: preferences.headerVisibility == .always && isHovered && !reduceMotion,
            customControls: controls,
            drag: $drag,
            onDragEnded: onDragEnded
        )
        .environment(\.dynamicBackgroundScheme, sampledScheme ?? colorScheme)
    }

    /// The material strip under the header: a blur over the content that fades out with a
    /// linear gradient, instead of a solid bar.
    private var headerBackdrop: some View {

        Rectangle()
            .fill(.regularMaterial)
            .mask {
                LinearGradient(colors: [.primary, .primary.opacity(0.5), .clear], startPoint: .top, endPoint: .bottom)
            }
            .compositingGroup()
            

       // Rectangle()
         //   .fill(.thickMaterial.blendMode(.color).quaternary)
            // Render the material's dark variant over dark content, so the
            // strip never reads as a light band on top of a dark pane.
            //.environment(\.colorScheme, sampledScheme ?? colorScheme)
//            .mask {
//                LinearGradient(stops: [
//                    .init(color: .black.opacity(1), location: 0),
//                    .init(color: .black.opacity(0.4), location: 0.6),
//                    .init(color: .clear, location: 1),
//                ], startPoint: .top, endPoint: .bottom)
//            }
            .frame(height: PaneTheme.headerHeight * 1.1)
            .clipShape(floatingHeaderShape)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
