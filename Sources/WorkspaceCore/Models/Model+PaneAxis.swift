//
//  Model+PaneAxis.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Foundation

/// The direction a ``PaneSplit`` divides its area in.
nonisolated public enum PaneAxis: String, Equatable, Codable, Sendable {
    /// Side by side, with a vertical divider between the two halves.
    case horizontal
    /// Stacked, with a horizontal divider between the two halves.
    case vertical
}
