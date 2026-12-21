//
//  View+Workspace.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/28/26.
//

import WorkspaceCore
import SwiftUI
import TabBarKit
import Boutique
import ViewCondition
import WindowSceneReader
import Inject

/// A window's sidebar and tiled panes in a shared well.
/// - Resizes and collapses the sidebar with the workspace preferences.
/// - Keeps transient pane state separate for each selected tab.
/// - Places sidebar previews outside the sidebar's clipping area.
/// The host supplies controllers through the environment and installs its own toolbar.
public struct WorkspaceView: View {
    @ObserveInjection var inject

    /// Creates the workspace component from host inputs, with pane content supplied
    /// through ``View/paneContent(_:content:)`` or the environment.
    init(workspacePaneContentStore: PaneContentStore?) {
        self.workspacePaneContentStore = workspacePaneContentStore
    }

    /// Creates the workspace component with the pane's content renderer.
    ///
    /// Equivalent to `WorkspaceView().paneContent(content)`.
    public init<Content: View>(@ViewBuilder paneContent: @escaping (Pane) -> Content) {
        self.init(workspacePaneContentStore: .render { AnyView(paneContent($0)) })
    }

    /// Creates the workspace component with a renderer that injects a host-owned
    /// library keyed by pane identity. Equivalent to
    /// `WorkspaceView().paneContent(library, content: content)`.
    public init<Library: Observable, Content: View>(
        _ library: Library,
        @ViewBuilder paneContent: @escaping (Library, Pane) -> Content
    ) {
        self.init(workspacePaneContentStore: .library(library, content: paneContent))
    }

    @Environment(WorkspaceController.self) private var controller
    @Environment(WorkspacePreferences.self) private var preferences
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive
    @Environment(\.paneContentStore) private var paneContentStore: PaneContentStore?

    /// The pane content renderer passed to the convenience initializers, which body
    /// installs around the whole workspace.
    private let workspacePaneContentStore: PaneContentStore?

    /// The sidebar's width while its edge is dragged. It's saved when the drag ends.
    @State private var liveSidebarWidth: Double?
    /// What the sidebar's rows report: the pane being renamed, and the row under the pointer.
    @State private var sidebarStore = SidebarStore()

    /// The coordinate space sidebar rows report their frames in, for the quick view.
    nonisolated public static let space = "workspace"

    public var body: some View {
        workspace
            .background(container.fill(.thickMaterial)
                .visible(if: preferences.isSidebarVisible, removeCompletely: true))
            // Border only while the sidebar is shown; the pane glass has its own edge.
            .overlay(container.stroke(.foreground.opacity(0.2), lineWidth: 0.5)
                .visible(if: preferences.isSidebarVisible))
            .coordinateSpace(.named(Self.space))
            // Over the panes and outside the sidebar's clip, where a row can't draw.
            .overlay(alignment: .topLeading) { SidebarQuickViewFlyout() }
            .environment(\.paneContentStore, workspacePaneContentStore ?? paneContentStore)
            .environment(sidebarStore)
            .enableInjection()
            .captureWindow()
    }

    /// Shape that wraps both sidebar ans workspace
    private var container: some Shape {
        RoundedRectangle(cornerRadius: PaneTheme.cornerRadius, style: .circular)
    }

    /// The sidebar and the handle that resizes it.
    private var sidebar: some View {
        HStack(spacing: 0) {
            SidebarView()
                .frame(width: liveSidebarWidth ?? SidebarTheme.clampedWidth(preferences.sidebarWidth))
            SidebarResizeHandle(liveWidth: $liveSidebarWidth)
                // The handle sits in the gap before the panes instead of taking room of its own.
                .padding(.trailing, -SidebarTheme.handleThickness)
                .zIndex(50)
        }
    }

    /// The main workspace content
    private var workspace: some View {
        HStack(spacing: 0) {
            if let tab = controller.selectedTab {
                ZStack {
                    if preferences.isSidebarVisible {
                        sidebar
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                } .clipped()


                        // Each tab keeps its own panes view, so a drag or a zoom in one tab never
                        // carries over to the next. Tabs swap at once, as in Rex.
                    PanesView(tab: tab)
                        .id(tab.id)
                        .transition(.identity)
                        .padding(preferences.isSidebarVisible ? PaneTheme.gap : 0)
                        .animation(.interactiveSpring, value: preferences.isSidebarVisible)
                }

            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
