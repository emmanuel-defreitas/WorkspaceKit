//
//  Model+PaneGeometry.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// A layout measured out in points.
nonisolated public struct PaneGeometry: Equatable, Sendable {
    /// Each pane's frame.
    public var panes: [Pane.ID: CGRect]
    /// Every split, outermost first.
    public var splits: [PaneSplitPlacement]
}
