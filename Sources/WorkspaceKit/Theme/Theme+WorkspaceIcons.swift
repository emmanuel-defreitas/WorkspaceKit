//
//  Theme+WorkspaceIcons.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import WorkspaceUI
import SwiftUI
import WorkspaceCore

/// Maps workspace icons to host icons. Defaults to the workspace's SF Symbols.
public struct WorkspaceIcons {
    private var replacements: [Icon: Icon]

    /// Replaces selected icons while retaining all others.
    public init(replacements: [Icon: Icon]) { self.replacements = replacements }

    /// The workspace's own SF Symbols, unchanged.
    public static let system = WorkspaceIcons(replacements: [:])

    /// Resolves an icon without changing the pane's saved representation.
    public func resolve(_ icon: Icon) -> Icon { replacements[icon] ?? icon }
}

/// The icon palette used throughout panes and the sidebar.
public extension EnvironmentValues {
    /// The symbol replacements visible to workspace controls in this subtree.
    @Entry var workspaceIcons: WorkspaceIcons = .system
}
