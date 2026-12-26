//
//  ButtonRole+PaneControl.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/17/26.
//

import SFSymbols
import SwiftUI

/// What a pane's window-style control stands for, which decides its color and its glyph.
///
/// - `none` is a plain gray light with no glyph.
/// - `close` is red with an X.
/// - `minimize` is yellow with a dash.
/// - `resize` is green with arrows that point outward, or inward while the pane is expanded.
public enum PaneControlButtonRole: Sendable, Equatable {
    /// An unassigned control with no standard window action.
    case none
    /// A close control with the standard close glyph.
    case accent
    /// A close control with the standard close glyph.
    case close
    /// A minimize control with the standard minimize glyph.
    case minimize
    /// A resize control that can indicate expansion or restoration.
    /// `Bool` to pass the state of the pane.
    case resize(Bool = false)

    /// The color the light wears while it's lit, as the window's own controls do.
    public var color: Color {
        switch self {
        case .none: PaneControlTheme.restingColor
        case .accent: .accentColor
        case .close: .init(.systemRed)
        case .minimize: .init(.yellow)
        case .resize: .init(.systemGreen)
        }
    }

    /// The glyph the light shows while hovered. `resize` reverses its arrows while the pane
    /// is expanded, to say it would shrink back.
    public var icon: Icon? {
        switch self {
        case .none: nil
        case .accent: nil
        case .close: .symbol(.xmark)
        case .minimize: .symbol(.minus)
        case .resize(let isExpanded): .symbol(isExpanded ? .arrowDownRightAndArrowUpLeft : .arrowUpLeftAndArrowDownRight)
        }
    }
}

/// When a pane control takes its role's color.
public enum PaneControlHighlight: Sendable {
    /// Colored whenever the window is in front, with the glyph on hover, like the window's
    /// own controls.
    case always
    /// A gray dot at rest; the role's color and glyph come up together on hover.
    case onHover
}
