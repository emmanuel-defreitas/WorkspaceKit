//
//  Model+PaneSplitPlacement.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// Where one split sits, and how its area divides.
nonisolated public struct PaneSplitPlacement: Identifiable, Equatable, Sendable {
    /// The divider’s split, including its axis, children and ratio.
    public var split: PaneSplit
    /// The split's whole area.
    public var rect: CGRect
    /// The split's length along its axis, minus the gap.
    public var available: CGFloat
    /// The first subtree's length along the axis.
    public var firstLength: CGFloat

    public var id: PaneSplit.ID { split.id }
}
