//
//  Model+PaneDropTarget.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// Where a dragged pane would land if dropped now.
nonisolated public enum PaneDropTarget: Equatable, Sendable {
    case pane(Pane.ID, PaneDropZone)
    /// Dragged above the panes, onto the tab bar: the pane gets a tab of its own.
    case newTab
}
