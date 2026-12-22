//
//  Extension+PaneEdge.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceUI
import SwiftUI

/// Menu and keyboard helpers for `PaneEdge`, used by the pane commands and menus.
public extension PaneEdge {
    /// The direction's name, as in "Split Right" and "Focus Pane Up".
    var label: LocalizedStringResource {
        switch self {
        case .left: "Left"
        case .right: "Right"
        case .top: "Up"
        case .bottom: "Down"
        }
    }

    /// The arrow key corresponding to this direction.
    var arrowKey: KeyEquivalent {
        switch self {
        case .left: .leftArrow
        case .right: .rightArrow
        case .top: .upArrow
        case .bottom: .downArrow
        }
    }

    /// The icon of a split toward this side.
    var splitIcon: Icon {
        switch self {
        case .left: .splitLeft
        case .right: .splitRight
        case .top: .splitUp
        case .bottom: .splitDown
        }
    }

    /// The icon of moving focus toward this side.
    var focusIcon: Icon {
        switch self {
        case .left: .focusLeft
        case .right: .focusRight
        case .top: .focusUp
        case .bottom: .focusDown
        }
    }

    /// The order menus list the sides in.
    static let menuOrder: [PaneEdge] = [.right, .left, .bottom, .top]
}
