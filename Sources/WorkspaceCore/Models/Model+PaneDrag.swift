//
//  Model+PaneDrag.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// A pane being dragged by its header: which pane, and where the pointer is in the panes'
/// coordinate space.
nonisolated public struct PaneDrag: Equatable, Sendable {
    /// Tracks a pane from its initial grab point to the latest pointer location.
    public init(paneID: Pane.ID, startLocation: CGPoint, location: CGPoint) { self.paneID = paneID; self.startLocation = startLocation; self.location = location }

    /// Name of the coordinate space the panes are laid out in.
    public static let space = "panes"

    /// The pane lifted by the header gesture.
    public var paneID: Pane.ID
    /// The initial grab point in the same coordinate space as the source frame.
    public var startLocation: CGPoint
    /// The latest pointer position in the pane area’s coordinate space.
    public var location: CGPoint
}
