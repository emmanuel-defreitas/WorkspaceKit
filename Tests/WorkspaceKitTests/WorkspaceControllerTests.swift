//
//  WorkspaceControllerTests.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Boutique
import SwiftUI
import Testing
import WorkspaceCore

/// Storage boundaries and synchronous controller behavior after package extraction.
@MainActor
@Suite struct WorkspaceControllerTests {
    @Test func externalStoreReceivesEditsAndRemainsAuthoritative() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let preferences = WorkspacePreferences(storage: storage)
        preferences.$motion.set(.off)
        let state = TestCollection()
        let controller = WorkspaceController(preferences: preferences,
            read: { state.value }, write: { state.value = $0; state.writes += 1 }
        )
        controller.splitPane(toward: .right)
        #expect(state.writes == 1)
        #expect(state.value.selected.selectedTab?.panes.count == 2)
        let tab = try #require(controller.selectedTab)
        let split = try #require(tab.layout.geometry(in: CGRect(x: 0, y: 0, width: 900, height: 600), gap: 8).splits.first)
        controller.resizeSplit(split.id, to: 0.7)
        #expect(state.writes == 2)
        controller.focusPane(try #require(tab.focusedPaneID))
        #expect(state.writes == 2)
        state.value = .starter()
        #expect(controller.selectedTab?.panes.count == 1)
        #expect(storage.object(forKey: "workspace.collection") == nil)
    }

    @Test func boutiqueAdapterRetainsSavedCollectionAndPreferenceKeys() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let preferences = WorkspacePreferences(storage: storage)
        preferences.$motion.set(.off)
        preferences.$headerVisibility.set(.always)
        let controller = WorkspaceController(preferences: preferences, storage: storage)
        controller.splitPane(toward: .bottom)
        let restoredPreferences = WorkspacePreferences(storage: storage)
        let restored = WorkspaceController(preferences: restoredPreferences, storage: storage)
        #expect(restored.collection == controller.collection)
        #expect(restoredPreferences.headerVisibility == .always)
        #expect(restoredPreferences.motion == .off)
    }
}

/// Observable host state used to test direct reads without a package-owned cache.
@MainActor @Observable
private final class TestCollection {
    var value = WorkspaceCollection.starter()
    var writes = 0
}
