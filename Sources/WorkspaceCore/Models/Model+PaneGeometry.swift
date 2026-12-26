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

    /// Creates the value from its fields.
    public init(panes: [Pane.ID: CGRect], splits: [PaneSplitPlacement]) {
        self.panes = panes
        self.splits = splits
    }

    /// The bounds the geometry was measured in: every pane frame and the gaps between them.
    public var bounds: CGRect {
        panes.values.reduce(CGRect.null) { $0.union($1) }
    }

    /// Where a pane sits, as its center in points and its corner area of the layout.
    ///
    /// The center is exact. The corners use a `1/10,000` tolerance, the same one the layout
    /// neighbour search uses. A full-size pane touches all four corners. A pane that
    /// touches only the top and leading edges has the single corner `.topLeading`.
    public func location(of paneID: Pane.ID, tolerance: CGFloat = 0.0001) -> Location? {
        guard let frame = panes[paneID] else { return nil }
        let center = Location.Center(x: frame.midX, y: frame.midY)
        var corners = Location.Corners()
        if abs(frame.minX - bounds.minX) <= tolerance, abs(frame.minY - bounds.minY) <= tolerance {
            corners.update(.topLeading)
        }
        if abs(frame.maxX - bounds.maxX) <= tolerance, abs(frame.minY - bounds.minY) <= tolerance {
            corners.update(.topTrailing)
        }
        if abs(frame.minX - bounds.minX) <= tolerance, abs(frame.maxY - bounds.maxY) <= tolerance {
            corners.update(.bottomLeading)
        }
        if abs(frame.maxX - bounds.maxX) <= tolerance, abs(frame.maxY - bounds.maxY) <= tolerance {
            corners.update(.bottomTrailing)
        }
        return Location(center: center, corners: corners)
    }

    /// A pane's place in the layout: the middle of its frame and the layout corners it reaches.
    public struct Location: Equatable, Sendable {
        /// The middle of the pane's frame, in points.
        public typealias Center = CGPoint

        /// The middle of the pane's frame, in points.
        public var center: Center

        /// The corners of the layout the pane's frame touches.
        public var corners: Corners

        /// Combines a measured center and the outer corners touched by the pane.
        public init(center: Center, corners: Corners) {
            self.center = center
            self.corners = corners
        }

        /// The corners a pane's frame reaches.
        public struct Corners: Equatable, Sendable {
            private var value: UInt8 = 0

            /// Creates a corner set for a pane that touches no outer corner.
            public init() {}

            /// True when the pane reaches the layout's top-leading corner.
            public var topLeading: Bool { contains(.topLeading) }
            /// True when the pane reaches the layout's top-trailing corner.
            public var topTrailing: Bool { contains(.topTrailing) }
            /// True when the pane reaches the layout's bottom-leading corner.
            public var bottomLeading: Bool { contains(.bottomLeading) }
            /// True when the pane reaches the layout's bottom-trailing corner.
            public var bottomTrailing: Bool { contains(.bottomTrailing) }

            /// Every corner the pane reaches, in reading order.
            public var all: [Corner] {
                Corner.allCases.filter { contains($0) }
            }

            func contains(_ corner: Corner) -> Bool {
                (value & corner.rawValue) != 0
            }

            mutating func update(_ corner: Corner) {
                value |= corner.rawValue
            }
        }

        /// A corner of the layout a pane can touch.
        public enum Corner: CaseIterable, Sendable {
            /// A corner shared by the pane frame and the full layout bounds.
            case topLeading, topTrailing, bottomLeading, bottomTrailing

            var rawValue: UInt8 {
                switch self {
                case .topLeading: 1 << 0
                case .topTrailing: 1 << 1
                case .bottomLeading: 1 << 2
                case .bottomTrailing: 1 << 3
                }
            }
        }
    }
}
