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
public enum PaneControlButtonRole: Sendable {
    case none
    case close
    case minimize
    case resize

    /// The color the light wears while it's lit, as the window's own controls do.
    public var color: Color {
        switch self {
        case .none: PaneControlTheme.restingColor
        case .close: Color(red: 255.0 / 255.0, green: 95.0 / 255.0, blue: 87.0 / 255.0)
        case .minimize: Color(red: 255.0 / 255.0, green: 189.0 / 255.0, blue: 46.0 / 255.0)
        case .resize: Color(red: 40.0 / 255.0, green: 200.0 / 255.0, blue: 64.0 / 255.0)
        }
    }

    /// The glyph the light shows while hovered. `resize` reverses its arrows while the pane
    /// is expanded, to say it would shrink back.
    public func icon(isExpanded: Bool = false) -> Icon? {
        switch self {
        case .none: nil
        case .close: .symbol(.xmark)
        case .minimize: .symbol(.minus)
        case .resize: .symbol(isExpanded ? .arrowDownRightAndArrowUpLeftCircleFill : .arrowUpLeftAndArrowDownRightCircleFill)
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
