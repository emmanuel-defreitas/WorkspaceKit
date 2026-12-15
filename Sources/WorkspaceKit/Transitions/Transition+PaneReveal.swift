//
//  Transition+PaneReveal.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI

/// Adds or closes a pane without fading it: the pane is uncovered from the outer side of the
/// panes toward its neighbour, which shrinks to make room at the same pace, and is covered
/// back the same way as it closes.
///
/// The clip is in the panes' coordinates, where `frame` is, because the pane is placed with
/// an offset. Once the pane is in, it isn't clipped at all, so the frame can change freely.
struct PaneReveal: Transition {
    /// The pane's frame, in the panes' coordinate space.
    let frame: CGRect
    /// The side the pane grows from. `nil` shows the pane at once.
    let edge: Edge?

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.clipShape(PaneRevealShape(frame: frame, edge: edge, progress: phase.isIdentity ? 1 : 0))
    }

    /// The side of the panes a pane sits against, which it grows from as it's added and
    /// shrinks toward as it closes. `nil` for a pane that fills the panes, which has no
    /// neighbour to make room.
    static func outerEdge(of frame: CGRect, in bounds: CGRect) -> Edge? {
        guard bounds.width > 0, bounds.height > 0 else { return nil }
        let dx = (frame.midX - bounds.midX) / bounds.width
        let dy = (frame.midY - bounds.midY) / bounds.height
        guard abs(dx) > 0.01 || abs(dy) > 0.01 else { return nil }
        if abs(dx) >= abs(dy) { return dx > 0 ? .trailing : .leading }
        return dy > 0 ? .bottom : .top
    }
}

/// The part of a pane that shows while it's being revealed.
nonisolated private struct PaneRevealShape: Shape {
    let frame: CGRect
    let edge: Edge?
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard let edge, progress < 1 else {
            // Fully revealed: a clip far larger than the pane, so it's as good as unclipped.
            return Path(rect.union(frame).insetBy(dx: -10_000, dy: -10_000))
        }
        var shown = frame
        switch edge {
        case .leading:
            shown.size.width *= progress
        case .trailing:
            shown.size.width *= progress
            shown.origin.x = frame.maxX - shown.width
        case .top:
            shown.size.height *= progress
        case .bottom:
            shown.size.height *= progress
            shown.origin.y = frame.maxY - shown.height
        }
        return Path(shown)
    }
}
