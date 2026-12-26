//
//  Theme+Sidebar.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// Metrics of the workspace's sidebar.
public enum SidebarTheme {
    /// Initial sidebar width before the user adjusts it.
    public static let defaultWidth: Double = 240
    /// The narrowest and widest the sidebar gets when its edge is dragged.
    public static let widthRange: ClosedRange<Double> = 180...360
    /// Thickness of the drag area along the sidebar's trailing edge.
    public static let handleThickness: CGFloat = 6
    /// Space between the sidebar's edges and its rows.
    public static let contentInset: CGFloat = 10

    // MARK: - Rows, after Rex's sidebar

    /// The height reserved for a sidebar row.
    public static let rowHeight: CGFloat = 34
    /// The corner radius of a sidebar row background.
    public static let rowCornerRadius: CGFloat = 16
    /// Space between a row's edges and what it holds. Section names line up with it.
    public static let rowInset: CGFloat = 8
    /// Space between two panes of one tab.
    public static let rowSpacing: CGFloat = 0
    /// Label size for the two lines below a pinned badge.
    public static let pinnedTitleSize: CGFloat = 11
    /// Maximum visible title lines before truncation.
    public static let pinnedTitleLines = 2
    /// Widen cards for titles that exceed this many lines at the standard width.
    public static let pinnedExpansionThreshold = 3
    /// Standard size of each card in the horizontally scrolling pinned section.
    public static let pinnedCardSize = CGSize(width: 100, height: 74)
    /// Separates idle cards from the pinned section in both appearances.
    public static let pinnedCardOpacity = 0.05
    /// Space between pinned cards and around the scrolling strip.
    public static let pinnedSpacing: CGFloat = 8
    /// Space between the panes of one tab and those of the next.
    public static let tabSpacing: CGFloat = 6
    /// Width and height of the card behind a row's icon.
    public static let chipSide: CGFloat = 20
    /// The corner radius of a sidebar chip.
    public static let chipCornerRadius: CGFloat = 6
    /// Width and height of the icon on the card.
    public static let chipIconSide: CGFloat = 16
    /// Spacing between the chip artwork and its title.
    public static let chipTitleSpacing: CGFloat = 8
    /// Outline style for a sidebar chip.
    public static let chipStroke = Color.primary.opacity(0.14)

    /// The card behind a row's icon. The pane on show gets the accent color, so it stands out.
    public static func chipFill(isSelected: Bool) -> Color {
        isSelected ? .accentColor : Color.systemControlBackground
    }

    /// Only the accent background needs a white glyph.
    public static func chipIcon(isSelected: Bool, isHovered: Bool) -> Color {
        isSelected ? .white : isHovered ? .primary : .secondary
    }

    // MARK: - Tab groups

    /// Height of a tab's name and its fold button, above its panes.
    public static let groupHeaderHeight: CGFloat = 34
    /// Width and height of the tab icon before the name.
    public static let groupIconSide: CGFloat = 16
    /// The gap between the group icon and neighboring content.
    public static let groupIconSpacing: CGFloat = 7
    /// Width and height of the arrow that says whether the section is folded.
    public static let groupArrowSide: CGFloat = 12
    /// How a tab's name brightens as the pointer comes onto it.
    public static let hoverAnimation: Animation = .easeOut(duration: 0.12)
    /// How far a tab's panes sit in from its name.
    public static let groupIndent: CGFloat = 0

    // MARK: - Close button, as on a tab

    /// Width and height of the round button that closes a row's pane.
    public static let closeButtonSide: CGFloat = 18
    /// Space between the close button and the row's trailing edge.
    public static let closeButtonInset: CGFloat = 6
    /// Width and height of the cross in the close button.
    public static let closeIconSide: CGFloat = 9
    /// Width and height of the pin in a pinned tab's unpin button, which is as big as the
    /// close button.
    public static let unpinIconSide: CGFloat = 11

    // MARK: - Quick view

    /// Size of the pane's miniature in the quick view.
    public static let previewSize = CGSize(width: 280, height: 175)
    /// The size the pane is laid out at before it's scaled down to ``previewSize``, so its
    /// content keeps the proportions it has in a real pane.
    public static let previewSourceSize = CGSize(width: 560, height: 350)
    /// Height of the pane's name above the miniature.
    public static let previewHeaderHeight: CGFloat = 20
    /// Vertical spacing between preview elements.
    public static let previewSpacing: CGFloat = 6
    /// Space between the sidebar's trailing edge and the quick view.
    public static let previewDistance: CGFloat = 8
    /// A row's background: brightest for the pane on show, fainter under the pointer.
    public static func rowFill(isSelected: Bool, isHovered: Bool) -> Color {
        guard isSelected || isHovered else { return .clear }
        if isSelected { return Color(.windowBackgroundColor).opacity(0.7) }
        return .primary.opacity(0.08)
    }

    /// Constrains a proposed sidebar width to the supported range.
    public static func clampedWidth(_ width: Double) -> Double {
        guard width.isFinite else { return defaultWidth }
        return min(max(width, widthRange.lowerBound), widthRange.upperBound)
    }
}
