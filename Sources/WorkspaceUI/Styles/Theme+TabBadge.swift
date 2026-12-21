//
//  Theme+TabBadge.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// Metrics and colors of ``TabBadgeView``, measured from Rex's tab bar (Modern style, dark,
/// comfortable density).
public enum TabBadgeTheme {
    /// Dims the whole inactive stack once so the glyph remains readable.
    public static let inactiveOpacity = 0.68

    // MARK: - Metrics

    /// Size of the front card.
    public static let cardSize = CGSize(width: 28, height: 20)
    /// Width and height of the icon on the front card.
    public static let glyphSide: CGFloat = 12
    /// Corner radius of the front card.
    public static let cornerRadius: CGFloat = 7
    /// How far each card behind the front one shows past the card before it.
    public static let peek: CGFloat = 1.8
    /// The initial rotation degree
    public static let rotationDegree: CGFloat = -Double.pi * 2
    /// How much shorter each card is than the one before it.
    public static let depthScale: CGFloat = 0.85
    /// The most cards a badge draws: "Show up to five pane icons in horizontal tabs."
    public static let maxCards = 3

    /// A card's height and corner radius, relative to the front card's.
    public static func scale(atDepth depth: Int) -> CGFloat {
        pow(depthScale, CGFloat(depth))
    }

    // MARK: - Surfaces

    /// A card's fill: a soft top-to-bottom gradient of the tint, or of gray without one. It is
    /// opaque, so the cards behind don't show through the front card.
    public static func fill(tint: Color?, _ scheme: ColorScheme) -> LinearGradient {
        let colors: [Color] = if let tint {
            [tint.mix(with: .white, by: 0.15), tint, tint.mix(with: .black, by: 0.1)]
        } else if scheme == .dark {
            [Color(white: 0.3), Color(white: 0.1)]
        } else {
            [Color(white: 1), Color(white: 0.95), Color(white: 0.78)]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    /// The dark line around each card, which separates it from the card behind.
    public static func outline(_ scheme: ColorScheme) -> Color {
        .black.opacity(scheme == .dark ? 0.8 : 0.2)
    }

    /// The faint light line just inside a card's edge.
    public static func highlight(_ scheme: ColorScheme) -> Color {
        .white.opacity(scheme == .dark ? 0.3 : 0.5)
    }
}
