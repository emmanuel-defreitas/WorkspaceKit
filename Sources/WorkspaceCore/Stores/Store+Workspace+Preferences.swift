//
//  Store+Workspace+Preferences.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import ActionKit
import Boutique
import SwiftUI

/// How the workspace looks and moves: the settings Rex groups under "Customize panes".
///
/// Each one is a Boutique `@StoredValue`, so it's saved in `UserDefaults` as soon as it
/// changes, and views bind controls to it with `preferences.$motion.binding`.
///
/// An on/off setting is described with ActionKit's `@ToggleAction`, which writes its label,
/// sound and keyboard shortcut beside it (`fadesInactivePanesAction`). Its menu command and
/// its button are drawn from that.
@Observable
public final class WorkspacePreferences {
    /// Uses the supplied suite; tests and previews should supply an isolated one.
    public init(storage: UserDefaults = .standard) {
        _motion = StoredValue(wrappedValue: PaneMotion.snappy, key: "workspace.preferences.motion", storage: storage)
        _headerVisibility = StoredValue(wrappedValue: PaneHeaderVisibility.onHover, key: "workspace.preferences.headerVisibility", storage: storage)
        _fadesInactivePanes = StoredValue(wrappedValue: true, key: "workspace.preferences.fadesInactivePanes", storage: storage)
        _autobalancesSplits = StoredValue(wrappedValue: true, key: "workspace.preferences.autobalancesSplits", storage: storage)
        _focusFollowsPointer = StoredValue(wrappedValue: false, key: "workspace.preferences.focusFollowsPointer", storage: storage)
        _isSidebarVisible = StoredValue(wrappedValue: true, key: "workspace.preferences.isSidebarVisible", storage: storage)
        _sidebarWidth = StoredValue(wrappedValue: SidebarTheme.defaultWidth, key: "workspace.preferences.sidebarWidth", storage: storage)
        _sidebarSection = StoredValue(wrappedValue: SidebarSection.tabs, key: "workspace.preferences.sidebarSection", storage: storage)
        _isPinnedSectionCollapsed = StoredValue(wrappedValue: false, key: "workspace.preferences.isPinnedSectionCollapsed", storage: storage)
        _isInspectorVisible = StoredValue(wrappedValue: false, key: "workspace.preferences.isInspectorVisible", storage: storage)
        _playsSounds = StoredValue(wrappedValue: true, key: "workspace.preferences.playsSounds", storage: storage)
    }



    // MARK: - Motion

    /// Snappy, Natural, or Off, for pane motion, focus changes, and the sidebar.
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.motion")
    public var motion = PaneMotion.snappy

    // MARK: - Panes

    /// Always shows pane headers, shows them on hover, or hides them.
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.headerVisibility")
    public var headerVisibility = PaneHeaderVisibility.onHover

    /// Fades the surface and content of panes without focus.
    @ToggleAction(
        label: "Fade Inactive Panes",
        description: "Dim the panes that don't have focus",
        sound: .toggle,
        shortcut: [.key(.control), .key(.cmd), .key(.i)]
    )
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.fadesInactivePanes")
    public var fadesInactivePanes = true

    /// Evens out a tab's panes when one opens or closes. Dragged dividers stay put.
    @ToggleAction(
        label: "Autobalance Splits",
        description: "Even out a tab's panes when one opens or closes",
        sound: .toggle,
        shortcut: [.key(.control), .key(.cmd), .key(.b)]
    )
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.autobalancesSplits")
    public var autobalancesSplits = true

    /// Focuses a pane when the pointer moves over it, without clicking.
    @ToggleAction(
        label: "Focus Follows Pointer",
        description: "Focus a pane when the pointer moves over it",
        sound: .toggle,
        shortcut: [.key(.control), .key(.cmd), .key(.p)]
    )
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.focusFollowsPointer")
    public var focusFollowsPointer = false

    // MARK: - Sidebar

    /// Shows the sidebar. Its action, `isSidebarVisibleAction`, is what the toolbar button
    /// and the View menu's command are drawn from.
    @ToggleAction(
        label: "Toggle Sidebar",
        description: "Show or hide the sidebar",
        sound: .toggle,
        shortcut: [.key(.control), .key(.cmd), .key(.s)]
    )
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.isSidebarVisible")
    public var isSidebarVisible = true

    /// The sidebar’s saved width in points.
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.sidebarWidth")
    public var sidebarWidth = SidebarTheme.defaultWidth

    /// Which of the sidebar's sections is on show.
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.sidebarSection")
    public var sidebarSection = SidebarSection.tabs

    /// Folds the sidebar's Pinned section down to its name.
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.isPinnedSectionCollapsed")
    public var isPinnedSectionCollapsed = false

    // MARK: - Inspector

    /// Shows the inspector, the panel on the trailing side for chat, tasks and other AI work.
    /// Its action, `isInspectorVisibleAction`, is what the View menu's command is drawn from.
    @ToggleAction(
        label: "Toggle Inspector",
        description: "Show or hide the inspector",
        sound: .toggle,
        shortcut: [.key(.option), .key(.cmd), .key(.i)]
    )
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.isInspectorVisible")
    public var isInspectorVisible = false

    // MARK: - Sounds

    /// Plays a short sound as controls are used. The host hands it to ActionKit's
    /// player, which every sound goes through.
    @ToggleAction(
        label: "Interface Sounds",
        description: "Play a short sound as controls are used",
        sound: .toggle,
        shortcut: [.key(.control), .key(.cmd), .key(.m)]
    )
    @ObservationIgnored
    @StoredValue(key: "workspace.preferences.playsSounds")
    public var playsSounds = true

    // MARK: - Derived

    /// The curve layout changes animate with. `nil` while the style is Off, or while Reduce
    /// Motion is on in System Settings.
    public var animation: Animation? {
        Animation.isReduced ? nil : motion.animation
    }
}
