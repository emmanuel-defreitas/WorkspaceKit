//
//  Extension+SidebarTheme.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import AppKit
import WorkspaceCore
import SwiftUI
import TabBarKit

/// The Mac sidebar uses the tab preview's inset.
public extension SidebarTheme {
    /// The quick view's whole height, used to keep it inside the workspace.
    static let previewPanelHeight: CGFloat =
        previewSize.height + previewHeaderHeight + previewSpacing + 2 * TabQuickViewTheme.inset

    /// Keep short cards uniform. For long names, find the narrowest width that fits
    /// two lines, capped so one card cannot take over the scrolling strip.
    static func pinnedCardWidth(for title: String) -> CGFloat {
        let inset = rowInset * 2
        let base = pinnedCardSize.width
        let font = NSFont.systemFont(ofSize: pinnedTitleSize)
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let lineHeight = NSLayoutManager().defaultLineHeight(for: font)
        func fits(_ lines: Int, at width: CGFloat) -> Bool {
            let bounds = (title as NSString).boundingRect(
                with: CGSize(width: width - inset, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attributes
            )
            return bounds.height <= CGFloat(lines) * lineHeight
        }

        guard !fits(pinnedExpansionThreshold, at: base) else { return base }
        var lower = base
        var upper = defaultWidth - 2 * (contentInset + pinnedSpacing)
        while upper - lower > 1 {
            let middle = floor((lower + upper) / 2)
            if fits(pinnedTitleLines, at: middle) {
                upper = middle
            } else {
                lower = middle
            }
        }
        return upper
    }
}
