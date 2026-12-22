//
//  Enum+WorkspaceAction.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import ActionKit
import WorkspaceUI
import SwiftUI

/// The things people do in the app that aren't an on/off setting: one case per action, with
/// the title, icon, sound and keyboard shortcut every control for it shares.
///
/// - A menu item, a toolbar button and a context menu item for the same action are all drawn
///   from its case, so they never disagree (`Button(.newTab) { }`).
/// - The sound is an ActionKit cue, picked by the job the action does: opening, closing,
///   moving between things.
/// - The shortcut belongs to the menu bar's command, which takes it with `shortcut(_:)`.
///   Context menus and buttons leave it out.
/// - An on/off setting is described beside its property instead, with ActionKit's
///   `@ToggleAction` (``WorkspacePreferences``).
nonisolated public enum WorkspaceAction: String, CaseIterable, Hashable, Sendable {

    // MARK: - Tabs

    /// A tab command for creating, closing, renaming or selecting a tab.
    case newTab, closeTab, closeOtherTabs, renameTab, nextTab, previousTab
    /// Changes whether a tab stays in the pinned group.
    case pinTab, unpinTab

    // MARK: - Workspaces

    /// Opens a workspace with a starter tab.
    case newWorkspace

    // MARK: - Panes

    /// Splits the focused pane on the indicated side when there is enough room.
    case splitRight, splitDown, splitLeft, splitUp
    /// Changes the presentation or arrangement of the selected tab.
    case zoomPane, restoreLayout, balancePanes, movePaneToNewTab
    /// Moves focus by direction or reading order.
    case focusLeft, focusRight, focusUp, focusDown, nextPane, previousPane
    /// Edits the title of a pane or removes it from its tab.
    case renamePane, closePane

    // MARK: - Chat


    // MARK: - By state

    /// Pinning for a tab that isn't pinned, unpinning for one that is.
    public static func pin(_ tab: WorkspaceTab) -> WorkspaceAction {
        tab.isPinned ? .unpinTab : .pinTab
    }

    // MARK: - By side

    /// The split toward a side of a pane.
    public static func split(_ edge: PaneEdge) -> WorkspaceAction {
        switch edge {
        case .left: .splitLeft
        case .right: .splitRight
        case .top: .splitUp
        case .bottom: .splitDown
        }
    }

    /// The move of focus toward a side.
    public static func focus(_ edge: PaneEdge) -> WorkspaceAction {
        switch edge {
        case .left: .focusLeft
        case .right: .focusRight
        case .top: .focusUp
        case .bottom: .focusDown
        }
    }

    // MARK: - Drawing

    /// What the action is called in a menu, on a button and to VoiceOver.
    public var title: LocalizedStringResource {
        switch self {
        case .newTab: "New Tab"
        case .closeTab: "Close Tab"
        case .closeOtherTabs: "Close Other Tabs"
        case .renameTab: "Rename Tab"
        case .nextTab: "Show Next Tab"
        case .previousTab: "Show Previous Tab"
        case .pinTab: "Pin Tab"
        case .unpinTab: "Unpin Tab"
        case .newWorkspace: "New Workspace"
        case .splitRight: "Split Right"
        case .splitDown: "Split Down"
        case .splitLeft: "Split Left"
        case .splitUp: "Split Up"
        case .zoomPane: "Zoom Pane"
        case .restoreLayout: "Restore Layout"
        case .balancePanes: "Balance Panes"
        case .movePaneToNewTab: "Move Pane to New Tab"
        case .focusLeft: "Focus Pane Left"
        case .focusRight: "Focus Pane Right"
        case .focusUp: "Focus Pane Up"
        case .focusDown: "Focus Pane Down"
        case .nextPane: "Next Pane"
        case .previousPane: "Previous Pane"
        case .renamePane: "Rename Pane"
        case .closePane: "Close Pane"
        }
    }

    /// The workspace symbol associated with the command.
    public var icon: Icon {
        switch self {
        case .newTab: .newTab
        case .closeTab, .closePane: .close
        case .closeOtherTabs: .closeOtherTabs
        case .renameTab, .renamePane: .renameTab
        case .nextTab: .nextTab
        case .previousTab: .previousTab
        case .pinTab: .pinTab
        case .unpinTab: .unpinTab
        case .newWorkspace: .newWorkspace
        case .splitRight: .splitRight
        case .splitDown: .splitDown
        case .splitLeft: .splitLeft
        case .splitUp: .splitUp
        case .zoomPane: .zoomPane
        case .restoreLayout: .restoreLayout
        case .balancePanes: .balancePanes
        case .movePaneToNewTab: .moveToNewTab
        case .focusLeft: .focusLeft
        case .focusRight: .focusRight
        case .focusUp: .focusUp
        case .focusDown: .focusDown
        case .nextPane: .nextPane
        case .previousPane: .previousPane
        }
    }

    // MARK: - Sound

    /// The cue played as the action runs.
    public var sound: ActionSound {
        switch self {
        case .newTab, .newWorkspace, .splitRight, .splitDown, .splitLeft, .splitUp:
            .open
        case .closeTab, .closeOtherTabs, .closePane:
            .close
        case .nextTab, .previousTab, .movePaneToNewTab, .nextPane, .previousPane,
             .focusLeft, .focusRight, .focusUp, .focusDown:
            .navigate
        case .zoomPane, .restoreLayout, .pinTab, .unpinTab:
            .toggle
        case .balancePanes, .renameTab, .renamePane:
            .tap
        }
    }

    // MARK: - Shortcut

    /// The keys of the action's command in the menu bar. `nil` for an action that has none.
    public var shortcut: ActionShortcut? {
        switch self {
        case .newTab: [.key(.cmd), .key(.t)]
        case .closeTab: [.key(.shift), .key(.cmd), .key(.w)]
        case .nextTab: [.key(.shift), .key(.cmd), .key(.rightBracket)]
        case .previousTab: [.key(.shift), .key(.cmd), .key(.leftBracket)]
        case .newWorkspace: [.key(.shift), .key(.cmd), .key(.n)]
        case .splitRight: [.key(.cmd), .key(.d)]
        case .splitDown: [.key(.shift), .key(.cmd), .key(.d)]
        case .splitLeft: [.key(.control), .key(.option), .key(.cmd), .key(.leftArrow)]
        case .splitUp: [.key(.control), .key(.option), .key(.cmd), .key(.upArrow)]
        case .zoomPane, .restoreLayout: [.key(.shift), .key(.cmd), .key(.return)]
        case .balancePanes: [.key(.control), .key(.cmd), .key(.equal)]
        case .movePaneToNewTab: [.key(.option), .key(.cmd), .key(.t)]
        case .focusLeft: [.key(.option), .key(.cmd), .key(.leftArrow)]
        case .focusRight: [.key(.option), .key(.cmd), .key(.rightArrow)]
        case .focusUp: [.key(.option), .key(.cmd), .key(.upArrow)]
        case .focusDown: [.key(.option), .key(.cmd), .key(.downArrow)]
        case .nextPane: [.key(.cmd), .key(.rightBracket)]
        case .previousPane: [.key(.cmd), .key(.leftBracket)]
        case .closePane: [.key(.option), .key(.cmd), .key(.w)]
        case .pinTab, .unpinTab: [.key(.control), .key(.cmd), .key(.t)]
        case .closeOtherTabs, .renameTab, .renamePane: nil
        }
    }
}
