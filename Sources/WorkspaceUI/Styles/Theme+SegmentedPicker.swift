//
//  Theme+SegmentedPicker.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import SwiftUI

/// Metrics, colors and motion of ``SegmentedPickerView``: a capsule track, and a pill of
/// glass on the segment that's picked.
public enum SegmentedPickerTheme {

    // MARK: - Metrics

    /// Height of the capsule track.
    public static let trackHeight: CGFloat = 32
    /// Space between the track's edge and the pill.
    public static let trackInset: CGFloat = 2
    /// Height of a segment and of the pill.
    public static let segmentHeight: CGFloat = trackHeight - 2 * trackInset
    /// Space between a segment's ends and what it holds.
    public static let segmentInset: CGFloat = 8
    /// Space between a segment's icon, its title and its count.
    public static let spacing: CGFloat = 6
    /// Width and height of a segment's icon.
    public static let iconSide: CGFloat = 15

    // MARK: - Count

    /// Height of the count's capsule, and its narrowest width.
    public static let countSide: CGFloat = 16
    /// Space between the capsule's ends and a count of two digits or more.
    public static let countInset: CGFloat = 5

    /// Separate the white count from the selected segment's light glass.
    public static let countOutline = Color.black.opacity(0.16)
    /// One physical pixel on a Retina display.
    public static let countOutlineWidth: CGFloat = 0.5

    /// The selected count stays white in both appearances.
    public static func countFill(isSelected: Bool, scheme: ColorScheme = .dark) -> Color {
        scheme == .light || isSelected ? .white : .primary.opacity(0.12)
    }

    /// White capsules always use black digits.
    public static func countText(isSelected: Bool, scheme: ColorScheme = .dark) -> Color {
        scheme == .light || isSelected ? .black : .secondary
    }

    // MARK: - Surfaces

    /// The capsule track behind the segments.
    public static func trackFill(_ scheme: ColorScheme, windowIsActive: Bool) -> Color {
        switch (scheme, windowIsActive) {
        case (.dark, true): .white.opacity(0.05)
        case (.dark, false): .white.opacity(0.03)
        default: .black.opacity(0.05)
        }
    }

    /// The blend mode of the track's fill.
    public static func fillBlendMode(_ scheme: ColorScheme) -> BlendMode {
        scheme == .dark ? .normal : .plusDarker
    }

    /// The glass of the pill: untinted in dark mode, a tint of the window's background in
    /// light mode.
    public static func selectionGlass(_ scheme: ColorScheme) -> Glass {
        scheme == .dark ? .regular : .regular.tint(windowBackground.opacity(0.25))
    }

    /// The color behind a window's content.
    private static var windowBackground: Color {
        #if os(macOS)
        Color(nsColor: .windowBackgroundColor)
        #else
        Color(uiColor: .systemBackground)
        #endif
    }

    // MARK: - Motion

    /// A segment lighting up under the pointer.
    public static let hoverAnimation: Animation = .easeOut(duration: 0.12)

    /// The pill gliding to the segment that was picked.
    public static let animation: Animation = .snappy(duration: 0.25)
}
