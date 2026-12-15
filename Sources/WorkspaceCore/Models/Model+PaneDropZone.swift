//
//  Model+PaneDropZone.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// Where a pane dragged onto another pane lands.
nonisolated public enum PaneDropZone: Equatable, Sendable {
    /// On that side of the other pane, which gives up half its room.
    case edge(PaneEdge)
    /// In the other pane's place, which takes the dragged pane's place.
    case swap
}
