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

        /// Whether the current pane can be minimized.
    @Entry
    public var canMinimize: Bool = false

        /// Performs a ``PaneControlAction`` for the current pane. `nil` outside a pane's header.
    @Entry
    public var paneControlActionHandler: PaneControlActionHandler? = nil

        /// Where the current pane's controls are shown: its header, or the minimized bar.
    @Entry
    public var paneControlPlacement: PaneControlPlacement = .header

        /// The split, arrange and custom options the surrounding pane offers from its zoom
        /// light's popover. `nil` outside a pane's header, where there is nothing to offer.
    @Entry
    public var paneWindowOptions: PaneWindowOptions? = nil

        /// The app's own scheme, for the zoom light's popover. A pane's header wears the scheme
        /// of the content behind it, but its popover opens on the app's glass. `nil` keeps the
        /// surrounding scheme.
    @Entry
    public var popoverColorScheme: ColorScheme? = nil

        /// Whether the enclosing interaction is currently dragging.
    @Entry
    public var isDragging: Bool = false
}
