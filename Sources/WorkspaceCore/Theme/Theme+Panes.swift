//
//  Theme+Panes.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI
import SwifterSwift

/// Pane metrics and colors, taken from Rex's "Modern" material style
/// (`MaterialStyles-Modern.json`, comfortable density).
public enum PaneTheme {

    // MARK: - Metrics

    /// Space between neighbouring panes; the divider handle sits inside it.
    public static let gap: CGFloat = 8
    /// Thickness of a divider's drag area, a little wider than the gap so it's easy to grab.
    public static let dividerHitThickness: CGFloat = 10
    /// Smallest width and height a pane gets while dividers are dragged.
    public static let minimumSize = CGSize(width: 180, height: 110)
    /// `pane.shape.cornerRadius`.
    public static let cornerRadius: CGFloat = 12
    /// Height of the strip along a pane's top edge that holds its title and buttons.
    public static let headerHeight: CGFloat = 44
    /// Height of the blur under a header, which fades out just below the strip.
    public static let headerBackdropHeight: CGFloat = 60
    /// Space between the icon, title and controls.
    public static let headerTitleSpacing: CGFloat = 8
    /// Distance the icon, title and controls descend together on hover.
    public static let headerHoverOffset: CGFloat = 4
    /// Width and height of a pane's icon in its header and drag preview.
    public static let iconSide: CGFloat = 16
    /// Larger glyphs help identify the panes in a tab preview.
    public static let previewIconSide: CGFloat = 20
    /// Keep the inline title clear of the icon before switching to a stack.
    public static let previewRowSpacing: CGFloat = 8
    /// Smaller vertical gap leaves room for the title in short panes.
    public static let previewStackSpacing: CGFloat = 4
    /// Keep preview labels clear of the rounded edges.
    public static let previewLabelInset: CGFloat = 6
    /// Match the space above the centered header icon at the pane edges.
    public static let headerInset = (headerHeight - iconSide) / 2
    /// Width and height of the icon in the middle of an empty pane.
    public static let placeholderIconSide: CGFloat = 40
    /// Opaque backing beneath the lifted pane's glass.
    public static let liftBackground = Color.systemWindowBackground
    /// Separate the dragged pane from the stationary drop target.
    public static let liftShadow = Color.black.opacity(0.2)
    /// Blur radius of the shadow under a lifted pane.
    public static let liftShadowRadius: CGFloat = 6
    /// Vertical displacement of the lifted pane’s shadow.
    public static let liftShadowOffset: CGFloat = 2
    /// How far the pointer travels before a press on a header becomes a drag.
    public static let dragThreshold: CGFloat = 4
    /// How close to a pane's middle, as a share of its size, a drop swaps instead of splits.
    public static let swapZoneReach: CGFloat = 0.18

    /// The rounded outline shared by the surface and content clip.
    public static var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    // MARK: - Surfaces

    /// What a pane is made of. Held in its active look, so the pane keeps its color when the
    /// window isn't in front.
    public static var surface: some ShapeStyle {
        Material.regular.materialActiveAppearance(.active)
    }

    /// Laid over ``surface`` to bring it to the grey the pane glass had in a front window
    /// (`#CCCCCC` in light mode).
    public static let surfaceShade = Color.black.opacity(0.14)

    /// The reference pane background in light appearance.
    public static let surfaceLight = Color(red: 0.969, green: 0.969, blue: 0.969)
    /// The reference pane background in dark appearance.
    public static let surfaceDark = Color(red: 0.133, green: 0.133, blue: 0.141)


    /// The soft shadow under a pane's card, which lifts it off the well a little. It stays
    /// inside the gap between panes.
    public static func shadow(_ scheme: ColorScheme) -> Color {
        .black.opacity(scheme == .dark ? 0.2 : 0.01)
    }
    /// How far the shadow spreads.
    public static let shadowRadius: CGFloat = 1
    /// How far the shadow sits below the card.
    public static let shadowOffset: CGFloat = 1

    /// `pane.glass.tint`: the window's canvas color laid into the glass.
    public static func glass(_ scheme: ColorScheme) -> Glass {
        .regular.tint(Color.systemWindowBackground.opacity(scheme == .dark ? 0.50 : 0.65))
    }

    /// Chooses a reference pane background for the current appearance.
    public static func surfaceColor(for scheme: ColorScheme) -> Color {
        if scheme == .dark {
            surfaceDark
        } else {
            surfaceLight
        }
    }

    /// `pane.fill`, laid over panes without focus. The focused pane's fill is clear.
    public static func inactiveFill(_ scheme: ColorScheme) -> Color {
        .black.opacity(scheme == .dark ? 0.15 : 0.05)
    }

    /// `pane.contentOpacity` and `activePane.contentOpacity`, for active and inactive windows.
    public static func contentOpacity(isFocused: Bool, windowIsActive: Bool) -> Double {
        switch (isFocused, windowIsActive) {
        case (true, true): 1
        case (true, false): 0.8
        case (false, true): 0.7
        case (false, false): 0.5
        }
    }

    // MARK: - Highlights

    /// The line drawn in the gap while a divider is hovered or dragged.
    public static let dividerHighlight = Color.accentColor.opacity(0.5)
    /// Fill and outline of the area a dragged pane would land in.
    public static let dropFill = Color.accentColor.opacity(0.16)
    /// The outline color of a proposed drop destination.
    public static let dropStroke = Color.accentColor.opacity(0.7)

    // MARK: - Motion

    /// Fades for things that follow the pointer: hover buttons and divider highlights.
    public static let hoverAnimation: Animation = .easeOut(duration: 0.15)
    /// A header turning light or dark as the content behind it changes.
    public static let headerSchemeAnimation: Animation = .easeInOut(duration: 0.2)
    /// The drop preview hopping between zones.
    public static let dropAnimation: Animation = .snappy(duration: 0.18)
    /// How long a pane restored from zoom stays above the others while it shrinks back.
    public static let zoomRestoreDuration: Duration = .milliseconds(350)
    /// Fades out the panes a zooming pane is about to cover, ahead of it.
    public static let zoomHide: Animation = .easeOut(duration: 0.1)
    /// Fades them back in as the pane restored from zoom finishes shrinking.
    public static let zoomReveal: Animation = .easeIn(duration: 0.18).delay(0.14)


}
