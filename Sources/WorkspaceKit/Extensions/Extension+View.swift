//
//  Extension+View.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import ActionKit
import SwiftUI
import WorkspaceCore

/// Menu shortcuts shared by workspace controls.
public extension View {
    func shortcut(_ action: WorkspaceAction) -> some View { actionShortcut(action.shortcut) }
}

/// Whether any ancestor view applied ``View/ignoringSafeAreaForPanes()`` (or plain
/// `.ignoreSafeArea()`), so a child can lay itself out against the window's full
/// bounds.
extension EnvironmentValues {
    @Entry var ignoresSafeArea: Bool = false
}

public extension View {
    /// Marks the view as ignoring the safe area for any child that reads
    /// `\.ignoresSafeArea`.
    ///
    /// Wraps the view in `.ignoreSafeArea()` and sets the environment value, so a
    /// descendant can opt in to edge-to-edge layout:
    ///
    ///     WorkspaceContainer()
    ///         .ignoringSafeAreaForPanes()
    ///
    ///     // Somewhere deeper:
    ///     @Environment(\.ignoresSafeArea) private var ignoresSafeArea
    func ignoringSafeAreaForPanes(edges: Edge.Set = .all) -> some View {
        ignoresSafeArea(edges: edges)
            .environment(\.ignoresSafeArea, true)
    }
}
