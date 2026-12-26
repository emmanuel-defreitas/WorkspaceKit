//
//  Extension+Environment.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//
import SwiftUI

/// Whether any ancestor view applied ``View/ignoringSafeAreaForPanes()`` (or plain
/// `.ignoreSafeArea()`), so a child can lay itself out against the window's full
/// bounds.
extension EnvironmentValues {
    @Entry public var ignoresSafeArea: Bool = false
        /// Combined height of the window's titlebar and toolbar
    @Entry public var titlebarHeight: CGFloat = 28
        /// X-coordinate right after the zoom (green) traffic light button
    @Entry public var trafficLightsTrailingX: CGFloat = 78
}
