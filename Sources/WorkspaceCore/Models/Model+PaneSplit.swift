//
//  Model+PaneSplit.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// A node of the layout tree that divides its area between two subtrees.
nonisolated public struct PaneSplit: Identifiable, Equatable, Codable, Sendable {
    /// Divides a layout along the given axis, assigning the specified fraction to the first child.
    public init(id: UUID, axis: PaneAxis, ratio: CGFloat, first: PaneLayout, second: PaneLayout, isPinned: Bool = false) { self.id = id; self.axis = axis; self.ratio = ratio; self.first = first; self.second = second; self.isPinned = isPinned }

    public let id: UUID
    /// `.horizontal` places the subtrees side by side; `.vertical` stacks them.
    public var axis: PaneAxis
    /// The share of the area the first subtree gets, from 0 to 1.
    public var ratio: CGFloat
    /// True once the divider was dragged by hand. Autobalancing leaves pinned splits alone,
    /// so a divider you placed stays put when panes open and close around it.
    public var isPinned = false
    /// The left or top subtree.
    public var first: PaneLayout
    /// The right or bottom subtree.
    public var second: PaneLayout

    /// Divides a rectangle at ``ratio``, with no gap between the halves.
    public func divide(_ rect: CGRect) -> (first: CGRect, second: CGRect) {
        switch axis {
        case .horizontal:
            let width = rect.width * ratio
            return (
                CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height),
                CGRect(x: rect.minX + width, y: rect.minY, width: rect.width - width, height: rect.height)
            )
        case .vertical:
            let height = rect.height * ratio
            return (
                CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: height),
                CGRect(x: rect.minX, y: rect.minY + height, width: rect.width, height: rect.height - height)
            )
        }
    }
}
