//
//  Model+PaneEdge.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Foundation

/// A side of a pane: where a split places the new pane, or which way focus moves.
nonisolated public enum PaneEdge: String, Equatable, Codable, Sendable, CaseIterable {
    /// A side of a pane used for splitting, focus navigation or insertion.
    case left, right, top, bottom

    /// The axis a split toward this side divides along.
    public var axis: PaneAxis {
        switch self {
        case .left, .right: .horizontal
        case .top, .bottom: .vertical
        }
    }

    /// The side facing this one.
    public var opposite: PaneEdge {
        switch self {
        case .left: .right
        case .right: .left
        case .top: .bottom
        case .bottom: .top
        }
    }

    /// True when a pane added on this side comes first in its split (left or top).
    public var isLeading: Bool { self == .left || self == .top }
}
