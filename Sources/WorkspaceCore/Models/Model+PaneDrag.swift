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
    /// Creates a value from its geometry inputs.
    public init(paneID: Pane.ID, startLocation: CGPoint, location: CGPoint) { self.paneID = paneID; self.startLocation = startLocation; self.location = location }

    /// Name of the coordinate space the panes are laid out in.
    public static let space = "panes"

    public var paneID: Pane.ID
    /// The initial grab point in the same coordinate space as the source frame.
    public var startLocation: CGPoint
    public var location: CGPoint
}
