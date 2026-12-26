//
//  Store+Sidebar.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import CoreGraphics
import Observation

/// What the sidebar's rows tell the rest of the workspace: which pane or pinned tab is being
/// renamed, and which row's icon the pointer rests on.
///
/// The sidebar is clipped to its own column, so a row can't draw its quick view beside
/// itself. It writes where the pointer is here, and `SidebarQuickViewFlyout`, which
/// `WorkspaceView` lays over the panes, reads it.
///
/// - Nothing here is saved.
@Observable
public final class SidebarStore {
    /// Starts with no editing session or hovered row.
    public init() {}


    /// A row whose icon the pointer is on.
    public struct Hover: Equatable {
        /// Tracks the pane under the pointer and its sidebar row rectangle.
        public init(place: PanePlace, rowFrame: CGRect) { self.place = place; self.rowFrame = rowFrame }
        /// The address used to resolve the preview’s content.
        public let place: PanePlace
        /// The row's frame in `WorkspaceView`'s coordinate space.
        public let rowFrame: CGRect
    }

    /// The pane whose title is a field, being renamed.
    public var editingPaneID: Pane.ID?
    /// The pinned tab whose name is a field, being renamed.
    public var editingTabID: WorkspaceTab.ID?
    /// The row whose icon the pointer is on, which opens that pane's quick view.
    public var hover: Hover?

    /// Ends any in-progress rename. A tap elsewhere in the workspace calls this, and
    /// the field's `FocusState` commit runs when focus drops.
    public func endEditing() {
        editingPaneID = nil
        editingTabID = nil
    }
}
