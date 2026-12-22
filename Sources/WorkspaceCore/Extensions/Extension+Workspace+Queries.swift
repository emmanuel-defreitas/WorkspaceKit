//
//  Extension+Workspace+Queries.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import Foundation

/// What a workspace can be asked without changing it.
nonisolated public extension Workspace {

    /// The current tab, or nil while a named workspace is awaiting its first tab.
    var selectedTab: WorkspaceTab? { tabs.first { $0.id == selectedTabID } }

    /// The selected tab’s position in the ordered tab array.
    var selectedTabIndex: Int? { tabs.firstIndex { $0.id == selectedTabID } }

    /// How many tabs can be pinned: what the stacked badge at the start of the tab bar
    /// can show a card for.
    static let maxPinnedTabs = 3

    /// The ordered prefix of tabs pinned in this workspace.
    var pinnedTabs: [WorkspaceTab] { tabs.filter(\.isPinned) }

    /// True while one more tab can be pinned.
    var canPinTab: Bool { pinnedTabs.count < Self.maxPinnedTabs }

    /// The pinned tab the stacked badge shows in front: the one on show, or the first.
    var frontPinnedTab: WorkspaceTab? {
        let pinned = pinnedTabs
        return pinned.first { $0.id == selectedTabID } ?? pinned.first
    }

    /// The tabs of the tab bar: every tab that isn't pinned.
    var unpinnedTabs: [WorkspaceTab] { tabs.filter { !$0.isPinned } }

    /// Returns the position of a tab ID, or nil if the tab has gone away.
    func index(of tabID: WorkspaceTab.ID) -> Int? { tabs.firstIndex { $0.id == tabID } }

    /// A new, untitled pane. It belongs to no tab until one takes it.
    func makePane() -> Pane {
        let taken = Set(tabs.flatMap(\.panes).map(\.title))
        return Pane(title: Pane.untitledTitle(avoiding: taken))
    }
}
