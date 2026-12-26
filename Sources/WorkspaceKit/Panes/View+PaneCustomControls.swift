//
//  View+PaneCustomControls.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/25/26.
//

import SwiftUI
import WorkspaceCore
import WorkspaceUI

public extension View {
    /// Replaces the pane's window-style lights with controls of your own.
    ///
    /// Apply this to the view returned by your pane renderer. The controls take the place
    /// of the standard minimize, zoom and close lights at the trailing end of the pane's
    /// header, and show and hide with them.
    ///
    /// ```swift
    /// WorkspaceView { pane in
    ///     Editor(pane)
    ///         .paneControls {
    ///             PaneControl(action: .minimize)
    ///             PaneControl(.accent, "Pin Pane") { pin(pane) }
    ///             PaneControl(action: .close)
    ///         }
    /// }
    /// ```
    ///
    /// - The controls are laid out in a row with the standard spacing, and hovering any of
    ///   them lights them all, as with the standard lights.
    /// - They render in the header, so they read the header's environment, not the
    ///   content's. Capture what the actions need in their closures.
    /// - `isZoomed` and `canZoom` are set in their environment for the pane they belong to.
    /// - While the pane is minimized, the controls that close or zoom it show beside its
    ///   restore button in the floating bar, with the roles, titles and icons given here.
    func paneControls<Controls: View>(@ViewBuilder _ controls: () -> Controls) -> some View {
        preference(
            key: PaneControlsKey.self,
            value: PaneControlsContent(
                view: AnyView(HStack(spacing: PaneControlTheme.spacing) { controls() })
            )
        )
    }
}

/// The controls panes' content hands up: first to its own header, then to the tab's
/// minimized bar.
nonisolated struct PaneControlsContent {
    /// The controls of the pane being rendered, until its cell claims them.
    var view: AnyView?
    /// The controls each pane's cell claimed, for the minimized bar above the cells.
    var byPane: [Pane.ID: AnyView] = [:]
}

nonisolated struct PaneControlsKey: PreferenceKey {
    // Computed, as a view can't be stored in a shared constant.
    static var defaultValue: PaneControlsContent { PaneControlsContent() }

    static func reduce(value: inout PaneControlsContent, nextValue: () -> PaneControlsContent) {
        let next = nextValue()
        if let view = next.view { value.view = view }
        value.byPane.merge(next.byPane) { _, new in new }
    }
}
