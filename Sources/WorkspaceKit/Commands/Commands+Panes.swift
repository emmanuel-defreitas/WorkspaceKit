//
//  Commands+Panes.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import ActionKit
import Boutique
import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// The Panes menu: everything that acts on the focused pane, with Rex's shortcuts, and the
/// pane preferences Rex keeps under "Customize panes".
///
/// - Every item leads with the SF Symbol of what it does (`Icon/symbol`). A menu draws
///   titles alone unless its items are given the title-and-icon label style.
/// - An item's title, icon, sound and shortcut come from its `WorkspaceAction`, or from the
///   `@ToggleAction` beside the setting it switches.
/// - A split is disabled while a new pane wouldn't fit on that side.
public struct PaneCommands: Commands {
    /// Builds the Panes menu and disables its items when the workspace route is hidden.
    public init(controller: WorkspaceController, preferences: WorkspacePreferences, showsWorkspace: Bool = true) { self.controller = controller; self.preferences = preferences; self.showsWorkspace = showsWorkspace }

    /// The controller that receives commands for the active tab.
    public let controller: WorkspaceController
    /// The settings edited by the Panes menu.
    public let preferences: WorkspacePreferences
    /// Where the window is. The commands act on the workspace, so they are off on routes
    /// that don't show it.
    public let showsWorkspace: Bool


    public var body: some Commands {
        CommandMenu("Panes") {
            Group {
                splitting
                Divider()
                arranging
                Divider()
                focusing
                Divider()
                customizing
                Divider()

                Button(.closePane) { controller.closePane() }
                    .shortcut(.closePane)
            }
            .disabled(!showsWorkspace)
            .labelStyle(.titleAndIcon)
        }
    }

    // MARK: - Sections

    private var splitting: some View {
        ForEach([PaneEdge.right, .bottom, .left, .top], id: \.self) { edge in
            Button(.split(edge)) { controller.splitPane(toward: edge) }
                .shortcut(.split(edge))
                .disabled(!controller.canSplit(toward: edge))
        }
    }

    @ViewBuilder
    private var arranging: some View {
        let tab = controller.selectedTab
        let isZoomed = tab?.zoomedPaneID != nil
        let zoom: WorkspaceAction = isZoomed ? .restoreLayout : .zoomPane

        Button(zoom) { controller.toggleZoom() }
            .shortcut(zoom)
            .disabled(tab?.canZoom != true)
        Button(.balancePanes) { controller.balancePanes() }
            .shortcut(.balancePanes)
            .disabled(tab?.canZoom != true || isZoomed)
        Button(.movePaneToNewTab) { controller.movePaneToNewTab() }
            .shortcut(.movePaneToNewTab)
            .disabled((tab?.panes.count ?? 0) < 2)
    }

    @ViewBuilder
    private var focusing: some View {
        ForEach(PaneEdge.allCases, id: \.self) { edge in
            Button(.focus(edge)) { controller.moveFocus(toward: edge) }
                .shortcut(.focus(edge))
        }
        Button(.nextPane) { controller.focusAdjacentPane(step: 1) }
            .shortcut(.nextPane)
        Button(.previousPane) { controller.focusAdjacentPane(step: -1) }
            .shortcut(.previousPane)
    }

    @ViewBuilder
    private var customizing: some View {
        Picker(
            "Animation Style",
            icon: .animationStyle,
            selection: preferences.$motion.binding.playing(.select)
        ) {
            ForEach(PaneMotion.allCases) { Text($0.title).tag($0) }
        }
        Picker(
            "Pane Headers",
            icon: .paneHeaders,
            selection: preferences.$headerVisibility.binding.playing(.select)
        ) {
            ForEach(PaneHeaderVisibility.allCases) { Text($0.title).tag($0) }
        }
        toggle(WorkspacePreferences.fadesInactivePanesAction, .fadeInactivePanes, preferences.$fadesInactivePanes.binding)
        toggle(WorkspacePreferences.autobalancesSplitsAction, .autobalanceSplits, preferences.$autobalancesSplits.binding)
        toggle(WorkspacePreferences.focusFollowsPointerAction, .focusFollowsPointer, preferences.$focusFollowsPointer.binding)
    }

    /// A setting's menu item, with the shortcut of its action.
    private func toggle(_ action: ToggleActionDescriptor, _ icon: Icon, _ isOn: Binding<Bool>) -> some View {
        Toggle(action, icon: icon, isOn: isOn)
            .actionShortcut(action.shortcut)
    }
}
