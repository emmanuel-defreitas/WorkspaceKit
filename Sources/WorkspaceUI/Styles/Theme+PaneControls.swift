//
//  Theme+PaneControls.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/18/26.
//

import SwiftUI

/// Metrics and colors of a pane's window-style controls (``PaneWindowControls`` and
/// ``PanelControlButtonStyle``), sized like the window's own traffic lights.
public enum PaneControlTheme {

    // MARK: - Metrics

    /// Width and height of one light.
    public static let side: CGFloat = 12
    /// Space between neighbouring lights.
    public static let spacing: CGFloat = 7
    /// How far the hit area reaches past the light on each side.
    public static let hitInset: CGFloat = 2
    /// Point size of the glyph inside a light.
    public static let glyphSize: CGFloat = 7.5
    /// Space between the lights and the edge of the capsule behind them.
    public static let groupInsets = EdgeInsets(top: 4, leading: 6, bottom: 4, trailing: 6)
    /// Space between the lights' capsule and the split options under it.
    public static let flyoutGap: CGFloat = 6
    /// Room a header needs under the lights for the split options to show in full.
    public static let flyoutRoom: CGFloat = 40

    // MARK: - Colors

    /// What a light wears at rest: a quiet gray, as on an inactive window.
    public static let restingColor = Color.gray.opacity(0.35)
    /// What a light wears while its button is disabled.
    public static let disabledColor = Color.gray.opacity(0.25)
    /// The hairline inside a light's edge, as on the window's controls.
    public static let strokeColor = Color.black.opacity(0.18)
    /// The glyph inside a lit light.
    public static let glyphColor = Color.black.opacity(0.65)
    /// The capsule behind the lights while the pointer is over them.
    public static let groupFill = Color.primary.opacity(0.08)
    /// The outline of the split options.
    public static let flyoutStroke = Color.primary.opacity(0.15)
    /// The shadow under the split options.
    public static let flyoutShadow = Color.black.opacity(0.22)

    // MARK: - Motion

    /// Fades for things that follow the pointer: lit lights and the capsule behind them.
    public static let hoverAnimation: Animation = .easeOut(duration: 0.15)
    /// How long the pointer rests on the green light before the split options open, so
    /// sweeping across the header doesn't flash them.
    public static let flyoutDwell: Duration = .milliseconds(120)
    /// How long the split options stay after the pointer leaves, so it can travel into them.
    public static let flyoutLinger: Duration = .milliseconds(160)
}
