//
//  Button+Configuration.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// The three axes that describe a ``ButtonView``, and the metrics each size stands for.
public extension ButtonView {

    /// Layout of the button.
    enum Style: CaseIterable {
        /// A compact circular icon intended for window and navigation toolbars.
        case toolbar
        /// A circular icon button.
        case iconOnly
        /// A text label with an optional leading icon.
        case `default`
        /// An icon with its label under it in small text, as in a navigation rail.
        case vertical
    }

    /// Visual treatment of the button.
    enum Variant: CaseIterable {
        /// Solid accent colour fill with white content. Use for the primary action.
        case accent
        /// Transparent with a hairline border.
        case outline
        /// Subtle neutral fill. Use for secondary actions.
        case filled
        /// Transparent until hovered or pressed.
        case ghost
        /// Accent coloured text with no chrome; underlines on hover.
        case link
    }

    /// Metrics of the button.
    enum Size: CaseIterable {
        /// A compact size for dense inline controls.
        case mini
        /// A small size for secondary actions.
        case small
        /// A regular size for common actions.
        case medium
        /// A larger size for prominent controls.
        case large
    }

    /// The button's outline: a circle for the icon styles, a rounded rectangle otherwise.
    static func borderShape(style: Style, size: Size) -> AnyShape {
        if style == .toolbar || style == .iconOnly {
            return AnyShape(.circle)
        }
        return AnyShape(RoundedRectangle(cornerRadius: size.cornerRadius, style: .continuous))
    }
}

public extension ButtonView.Size {

    /// The title font for this button size.
    var font: Font {
        switch self {
                case .mini: .caption
        case .small: .subheadline
        case .medium: .body
        case .large: .title3
        }
    }

    /// Width and height of the button's icon.
    var iconSide: CGFloat {
        switch self {
                case .mini: 10
        case .small: 14
        case .medium: 16
        case .large: 20
        }
    }

    /// Fixed height of the control; icon-only styles use this for width as well.
    var controlHeight: CGFloat {
        switch self {
                case .mini: 24
        case .small: 24
        case .medium: 32
        case .large: 40
        }
    }

    /// Width and height of a `vertical` button, which fits the icon and one line of label.
    var verticalSide: CGFloat {
        switch self {
                case .mini: 32
        case .small: 40
        case .medium: 48
        case .large: 56
        }
    }

    /// Space between the icon and the label under it in a `vertical` button.
    var verticalSpacing: CGFloat { 3 }

    /// Space between the label and the horizontal edges.
    var horizontalPadding: CGFloat {
        switch self {
                case .mini: 7
        case .small: 8
        case .medium: 12
        case .large: 16
        }
    }

    /// Rounding applied to the button background at this size.
    var cornerRadius: CGFloat {
        switch self {
                case .mini: 8

        case .small: 10
        case .medium: 14
        case .large: 16
        }
    }

    /// The gap between the symbol and label.
    var iconSpacing: CGFloat {
        switch self {
                case .mini: 2
        case .small: 4
        case .medium: 6
        case .large: 8
        }
    }
}
