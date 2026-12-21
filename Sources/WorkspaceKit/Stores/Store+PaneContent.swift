//
//  Store+PaneContent.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import SwiftUI
import WorkspaceCore

/// The host's pane content, shared by live panes and sidebar previews. The host owns
/// its model lifetime and keys document state by the stable pane identity.
enum PaneContentStore {
    /// Renders application content for a stable pane identity.
    case render(@MainActor (Pane) -> AnyView)

    /// A renderer that injects a host-owned library keyed by pane identity.
    static func library<Library: Observable>(
        _ library: Library,
        content: @escaping (Library, Pane) -> some View
    ) -> PaneContentStore {
        .render { AnyView(content(library, $0)) }
    }

    /// The content for a pane.
    @MainActor
    func view(for pane: Pane) -> AnyView {
        switch self {
        case let .render(content):
            content(pane)
        }
    }
}

extension EnvironmentValues {
    @Entry var paneContentStore: PaneContentStore? = nil
}

public extension View {
    /// Supplies application content for each stable pane identity.
    ///
    /// The same renderer supplies the live pane and the sidebar miniature. Host
    /// document state stays outside the package and should be keyed by the pane's
    /// stable identifier. Without content, the original icon and title placeholder
    /// appears.
    func paneContent<Content: View>(
        @ViewBuilder content: @escaping (Pane) -> Content
    ) -> some View {
        environment(\.paneContentStore, .render { AnyView(content($0)) })
    }

    /// Supplies application content for each stable pane identity, injecting a
    /// host-owned library keyed by pane identity.
    ///
    /// The renderer reads the library, so a change to it redraws only the panes that
    /// read it. The sidebar miniature updates too.
    func paneContent<Library: Observable, Content: View>(
        _ library: Library,
        @ViewBuilder content: @escaping (Library, Pane) -> Content
    ) -> some View {
        environment(\.paneContentStore, .library(library, content: content))
    }
}
