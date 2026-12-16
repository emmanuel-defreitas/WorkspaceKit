//
//  Enum+SidebarSection.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

/// The sections of the sidebar, picked with the segmented control at its top
/// (``SidebarView``).

import WorkspaceUI
nonisolated public enum SidebarSection: String, CaseIterable, Codable, Identifiable, Sendable {
    /// What isn't about one tab. Empty for now.
    case general
    /// The outline of the workspace on show: its tabs, each with its panes.
    case tabs

    public var id: String { rawValue }

    /// The section's name on its segment.
    public var title: String {
        switch self {
        case .general: "General"
        case .tabs: "Tabs"
        }
    }

    /// The icon before the name.
    public var icon: Icon {
        switch self {
        case .general: .tree
        case .tabs: .workspaceTabs
        }
    }
}
