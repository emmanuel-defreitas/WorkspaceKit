//
//  Model+Workspace.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Foundation
import TabRouting

/// A window's tabs and which one is showing: what Rex calls a session.
///
/// This is the whole value Boutique saves between launches, so everything in it is plain,
/// `Codable` data. Changing its shape drops the saved workspace, and the app starts from
/// ``starter(name:)`` again.
///
/// Rules this type keeps:
/// - There is always at least one tab. Closing the last one replaces it with a fresh tab.
/// - ``selectedTabID`` always names a tab.
/// - A new pane is titled "Untitled", numbered from 2 while another pane holds that title.
/// - Pinned tabs come first in ``tabs``, in the order they were pinned.
/// - No more than ``maxPinnedTabs`` tabs are pinned.
/// - A tab New Tab opened is discarded when another tab is shown, unless something was done
///   to it first: a rename, a click in it, a split, a move, a pin.
///
/// What the workspace can be asked without changing it is in `Workspace+Queries.swift`.
nonisolated public struct Workspace: Identifiable, Equatable, Codable, Sendable {
    public let id: UUID
    /// The user-facing name of the workspace.
    public var name: String
    /// Tabs in display order with pinned tabs first.
    public private(set) var tabs: [WorkspaceTab]
    /// The stable identity of the selected tab.
    public private(set) var selectedTabID: WorkspaceTab.ID

    /// The kind of pane new panes opened by hand get. Panes opened through
    /// ``WorkspaceController/openPane(of:title:icon:toward:)`` record their own kind instead.
    /// Saved with the workspace; a save without it reads as the default kind.
    public var defaultPaneKind: PaneKind = PaneKind()

    /// The workspace a first launch opens: one tab holding one pane.
    public static func starter(name: String = "Workspace") -> Workspace {
        var workspace = Workspace(id: UUID(), name: name, tabs: [], selectedTabID: UUID())
        workspace.addTab(isUntouched: false)
        return workspace
    }

    /// A workspace with a given identity and name: what `@Workspace` installs.
    public static func named(id: UUID, name: String) -> Workspace {
        Workspace(id: id, name: name, tabs: [], selectedTabID: UUID())
    }

    private init(id: UUID, name: String, tabs: [WorkspaceTab], selectedTabID: WorkspaceTab.ID) {
        self.id = id
        self.name = name
        self.tabs = tabs
        self.selectedTabID = selectedTabID
    }

    // A save without `defaultPaneKind` reads as the default kind, so old saves keep working.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        tabs = try container.decode([WorkspaceTab].self, forKey: .tabs)
        selectedTabID = try container.decode(WorkspaceTab.ID.self, forKey: .selectedTabID)
        defaultPaneKind = try container.decodeIfPresent(PaneKind.self, forKey: .defaultPaneKind) ?? PaneKind()
    }

    // MARK: - Panes

    /// Changes one tab in place. Does nothing when the tab is gone.
    ///
    /// `touching`: `false` for a change nobody asked for, such as focus following
    ///   the pointer, which leaves a new tab untouched.
    public mutating func updateTab(_ tabID: WorkspaceTab.ID, touching: Bool = true, _ change: (inout WorkspaceTab) -> Void) {
        guard let index = index(of: tabID) else { return }
        change(&tabs[index])
        if touching { tabs[index].isUntouched = false }
    }

    /// Changes the tab that's showing.
    public mutating func updateSelectedTab(touching: Bool = true, _ change: (inout WorkspaceTab) -> Void) {
        updateTab(selectedTabID, touching: touching, change)
    }

    /// Takes a pane out of its tab and gives it a tab of its own, right after the one it left.
    public mutating func movePaneToNewTab(_ paneID: Pane.ID, from tabID: WorkspaceTab.ID, autobalance: Bool) {
        guard let index = index(of: tabID),
              let pane = tabs[index].remove(paneID, autobalance: autobalance)
        else { return }
        let tab = WorkspaceTab(pane: pane)
        // A pane that leaves a pinned tab opens after the pinned ones.
        tabs.insert(tab, at: max(index + 1, pinnedTabs.count))
        router.selectTab(tab.id)
    }

    // MARK: - Tabs

    /// Opens a tab with one new pane at the end of the row, and selects it.
    ///
    /// `isUntouched`: `true` for a tab somebody asked for, which goes away again
    ///   if they leave it as it opened.
    public mutating func addTab(isUntouched: Bool = true) {
        var tab = WorkspaceTab(pane: makePane())
        tab.isUntouched = isUntouched
        router.open(tab)
    }

    /// Keeps the saved keys unchanged while routing the row as a single value.
    private var router: TabRouter<WorkspaceTab> {
        get { TabRouter(tabs: tabs, selectedTabID: selectedTabID, maxPinnedTabs: Self.maxPinnedTabs) }
        set {
            tabs = newValue.tabs
            selectedTabID = newValue.selectedTabID
        }
    }

    /// Selects a tab by ID, discarding a previous untouched tab when applicable.
    public mutating func selectTab(_ tabID: WorkspaceTab.ID) { router.selectTab(tabID) }

    /// Selects a tab by its zero-based display position.
    public mutating func selectTab(at index: Int) { router.selectTab(at: index) }

    /// Steps through the tab list, wrapping around its ends.
    public mutating func selectAdjacentTab(step: Int) { router.selectAdjacentTab(step: step) }

    /// Closes one tab and maintains a valid selection.
    public mutating func closeTab(_ tabID: WorkspaceTab.ID) {
        router.closeTab(tabID) { WorkspaceTab(pane: Pane(title: Pane.untitledTitle)) }
    }

    /// Closes the other tabs and selects the retained tab.
    public mutating func closeOtherTabs(keeping tabID: WorkspaceTab.ID) {
        router.closeOtherTabs(keeping: tabID)
    }

    /// Reorders a tab while respecting the pinned group.
    public mutating func moveTab(_ tabID: WorkspaceTab.ID, toIndex destination: Int) {
        router.moveTab(tabID, toIndex: destination)
    }

    /// Updates the tab’s pinned status and its position in the list.
    public mutating func setPinned(_ isPinned: Bool, for tabID: WorkspaceTab.ID) {
        router.setPinned(isPinned, for: tabID)
    }

    /// Names a tab by hand. An empty name puts the focused pane's title back.
    public mutating func renameTab(_ tabID: WorkspaceTab.ID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        router.updateTab(tabID) { $0.customTitle = trimmed.isEmpty ? nil : trimmed }
    }

    // MARK: - Panes of any tab

    /// Closes a pane of any tab. Closing a tab's only pane closes the tab, as Rex does.
    public mutating func closePane(_ paneID: Pane.ID, inTab tabID: WorkspaceTab.ID, autobalance: Bool) {
        guard let tab = tabs.first(where: { $0.id == tabID }), tab.pane(paneID) != nil else { return }
        guard tab.panes.count > 1 else {
            closeTab(tabID)
            return
        }
        updateTab(tabID) { $0.remove(paneID, autobalance: autobalance) }
    }

    // MARK: - Tabs moving between workspaces

    /// Takes a tab out and returns it, the way ``closeTab(_:)`` closes one, so the workspace
    /// is never left empty. Returns `nil` when the tab isn't here.
    public mutating func takeTab(_ tabID: WorkspaceTab.ID) -> WorkspaceTab? {
        guard let tab = tabs.first(where: { $0.id == tabID }) else { return nil }
        closeTab(tabID)
        return tab
    }

    /// Puts a tab from another workspace at the end, or after the pinned tabs if it is
    /// pinned, and selects it. A pinned tab arrives unpinned when there is no room for it
    /// among the pinned ones.
    public mutating func receiveTab(_ tab: WorkspaceTab) {
        guard index(of: tab.id) == nil else { return }
        var tab = tab
        tab.isUntouched = false
        tab.isPinned = tab.isPinned && canPinTab
        tabs.insert(tab, at: tab.isPinned ? pinnedTabs.count : tabs.count)
        router.selectTab(tab.id)
    }
}
