//
//  Theme+Rail.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import CoreGraphics

/// Metrics of the navigation rail down the window's leading edge.
public enum RailTheme {
    /// Keeps inactive navigation buttons legible against the window background.
    public static let inactiveOpacity = 0.8
    /// Space between one rail button and the next.
    public static let buttonSpacing: CGFloat = 6
    /// Space between the window's leading edge and the rail's buttons.
    public static let leadingInset: CGFloat = 10
    /// Space between the rail's last button and the window's bottom edge.
    public static let bottomInset: CGFloat = 12
}
