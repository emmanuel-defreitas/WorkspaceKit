//
//  WorkspaceTests.swift
//  Corpora
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import Foundation
import Testing
@testable import WorkspaceCore
@testable import WorkspaceKit

/// The rules a ``Workspace`` keeps about its pinned tabs.
@Suite struct WorkspaceTests {

    /// A workspace with a number of tabs, none of them pinned.
    private func workspace(tabCount: Int) -> Workspace {
        var workspace = Workspace.starter()
        while workspace.tabs.count < tabCount { workspace.addTab(isUntouched: false) }
        return workspace
    }

    @Test func routingPreservesSavedFieldsAndTemporaryTabRules() throws {
        var workspace = Workspace.starter()
        let original = workspace.selectedTabID
        workspace.addTab()
        workspace.selectTab(original)
        #expect(workspace.tabs.count == 1)

        workspace.addTab()
        let renamed = workspace.selectedTabID
        workspace.renameTab(renamed, to: "  Notes  ")
        workspace.selectAdjacentTab(step: -1)
        #expect(workspace.selectedTabID == original)
        #expect(workspace.tabs.last?.customTitle == "Notes")

        let data = try JSONEncoder().encode(workspace)
        let fields = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(Set(fields.keys) == ["id", "name", "tabs", "selectedTabID", "defaultPaneKind"])
        var restored = try JSONDecoder().decode(Workspace.self, from: data)
        #expect(restored == workspace)
        restored.closeTab(original)
        #expect(restored.selectedTabID == renamed)
        restored.closeTab(renamed)
        #expect(restored.tabs.count == 1)
        #expect(restored.selectedTab?.title == Pane.untitledTitle)
    }

    @Test func pinningStopsAtTheLimit() {
        var workspace = workspace(tabCount: Workspace.maxPinnedTabs + 2)
        for tab in workspace.tabs { workspace.setPinned(true, for: tab.id) }

        #expect(workspace.pinnedTabs.count == Workspace.maxPinnedTabs)
        #expect(workspace.unpinnedTabs.count == 2)
        #expect(!workspace.canPinTab)
    }

    @Test func unpinningMakesRoomForAnotherTab() throws {
        var workspace = workspace(tabCount: Workspace.maxPinnedTabs + 1)
        for tab in workspace.tabs { workspace.setPinned(true, for: tab.id) }
        let left = try #require(workspace.unpinnedTabs.first)

        workspace.setPinned(false, for: try #require(workspace.pinnedTabs.first).id)
        #expect(workspace.canPinTab)

        workspace.setPinned(true, for: left.id)
        #expect(workspace.pinnedTabs.last?.id == left.id)
        #expect(workspace.pinnedTabs.count == Workspace.maxPinnedTabs)
    }

    @Test func pinnedTabsComeFirst() {
        var workspace = workspace(tabCount: 3)
        workspace.setPinned(true, for: workspace.tabs[2].id)

        #expect(workspace.tabs.first?.isPinned == true)
        #expect(workspace.tabs.dropFirst().allSatisfy { !$0.isPinned })
    }

    @Test func theBadgeShowsThePinnedTabOnShowInFront() {
        var workspace = workspace(tabCount: 3)
        #expect(workspace.frontPinnedTab == nil)

        let first = workspace.tabs[0].id
        let second = workspace.tabs[1].id
        workspace.setPinned(true, for: first)
        workspace.setPinned(true, for: second)

        workspace.selectTab(second)
        #expect(workspace.frontPinnedTab?.id == second)

        // With a tab that isn't pinned on show, the first pinned one is in front.
        workspace.selectTab(workspace.tabs[2].id)
        #expect(workspace.frontPinnedTab?.id == first)
    }

    @Test func aPinnedTabArrivesUnpinnedWhenThereIsNoRoom() throws {
        var full = workspace(tabCount: Workspace.maxPinnedTabs)
        for tab in full.tabs { full.setPinned(true, for: tab.id) }

        var other = workspace(tabCount: 2)
        let moving = other.tabs[0].id
        other.setPinned(true, for: moving)
        let taken = other.takeTab(moving)
        let tab = try #require(taken)
        #expect(tab.isPinned)

        full.receiveTab(tab)
        #expect(full.pinnedTabs.count == Workspace.maxPinnedTabs)
        #expect(full.tabs.last?.id == moving)
        #expect(full.tabs.last?.isPinned == false)
        #expect(full.selectedTabID == moving)
    }
}
