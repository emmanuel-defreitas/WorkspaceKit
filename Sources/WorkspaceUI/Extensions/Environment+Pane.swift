//
//  Environment+Pane.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//

import SwiftUI

extension EnvironmentValues {

        /// Whether the surrounding pane allows another split.
    @Entry
    public var canSplit: Bool = false

        /// Whether the surrounding layout permits resizing.
    @Entry
    public var canResize: Bool = false

        /// Whether the current pane fills its tab.
    @Entry
    public var isZoomed: Bool = false

        /// Whether the zoom command is available to the popover.
    @Entry
    public var canZoom: Bool = false

        /// Whether the enclosing interaction is currently dragging.
    @Entry
    public var isDragging: Bool = false
}
