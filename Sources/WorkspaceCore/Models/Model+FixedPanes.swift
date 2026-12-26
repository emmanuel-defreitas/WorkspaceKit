//
//  Model+FixedPanes.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import CoreGraphics
import Foundation

/// A set of panes whose arrangement is decided ahead of time and never changes: what a
/// route shows in place of a workspace's tabs.
///
/// - Every pane in ``panes`` is in ``layout``, and the layout holds no other pane.
/// - It has no way to split, close, move or resize: it is built whole and stays as built.
nonisolated public struct FixedPanes: Equatable, Sendable {
    /// The content descriptors referenced by the fixed layout.
    public let panes: [Pane]
    /// The immutable arrangement of the supplied pane IDs.
    public let layout: PaneLayout

    /// One pane filling the area.
    public static func single(_ pane: Pane) -> FixedPanes {
        FixedPanes(panes: [pane], layout: .pane(pane.id))
    }

    /// Two panes side by side.
    ///
    /// `ratio`: The share of the width the leading pane gets, from 0 to 1.
    public static func columns(_ leading: Pane, _ trailing: Pane, ratio: CGFloat) -> FixedPanes {
        let split = PaneSplit(
            id: UUID(),
            axis: .horizontal,
            ratio: ratio,
            first: .pane(leading.id),
            second: .pane(trailing.id)
        )
        return FixedPanes(panes: [leading, trailing], layout: .split(split))
    }
}
