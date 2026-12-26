//
//  PaneKindTests.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import SwiftUI
import Testing
import WorkspaceCore
@testable import WorkspaceKit

/// The pane kind registry, and the kind helpers for opening kinds of panes.
@MainActor
@Suite struct PaneKindTests {

    private func makeController(storage: UserDefaults) -> WorkspaceController {
        WorkspaceController(storage: storage)
    }

    @Test func registeringKeepsOrderAndTheDefaultKindFirst() {
        let registry = PaneKindRegistry()
        registry.register(PaneKind(rawValue: "reader")) { _ in Text("Reader") }
        registry.register(PaneKind(rawValue: "inspector")) { _ in Text("Inspector") }
        #expect(registry.kinds == [PaneKind(), PaneKind(rawValue: "reader"), PaneKind(rawValue: "inspector")])
    }

    @Test func anOpenPaneRecordsItsKindAndKeepsFocus() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let control = makeController(storage: storage)
        let registry = PaneKindRegistry()
        registry.register(PaneKind(rawValue: "notes")) { _ in Text("Notes") }
        control.paneKindRegistry = registry

        control.openPane(of: PaneKind(rawValue: "notes"), title: "Notes")
        let pane = try #require(control.selectedTab?.panes.last)
        #expect(control.selectedTab?.paneKinds[pane.id] == PaneKind(rawValue: "notes"))
        #expect(control.selectedTab?.focusedPaneID == pane.id)
    }

    @Test func anUnregisteredKindFallsBackToTheWorkspaceDefault() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let control = makeController(storage: storage)
        let registry = PaneKindRegistry()
        registry.register(PaneKind(rawValue: "reader")) { _ in Text("Reader") }
        control.paneKindRegistry = registry

        control.openPane(of: PaneKind(rawValue: "missing"))
        let pane = try #require(control.selectedTab?.panes.last)
        #expect(control.selectedTab?.paneKinds[pane.id] == PaneKind())
    }

    @Test func aKnownKindSurvivesSaveAndRestore() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let control = makeController(storage: storage)
        let registry = PaneKindRegistry()
        registry.register(PaneKind(rawValue: "notes")) { _ in Text("Notes") }
        control.paneKindRegistry = registry

        control.openPane(of: PaneKind(rawValue: "notes"), title: "Notes")
        let pane = try #require(control.selectedTab?.panes.last)

        let restored = makeController(storage: storage)
        #expect(restored.collection == control.collection)
        #expect(restored.selectedTab?.paneKinds[pane.id] == PaneKind(rawValue: "notes"))
    }

    @Test func closingAPaneForgetsItsKind() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let control = makeController(storage: storage)
        let registry = PaneKindRegistry()
        registry.register(PaneKind(rawValue: "notes")) { _ in Text("Notes") }
        control.paneKindRegistry = registry

        control.openPane(of: PaneKind(rawValue: "notes"), title: "Notes")
        let paneID = try #require(control.selectedTab?.panes.last?.id)
        control.closePane(paneID)
        #expect(control.selectedTab?.paneKinds[paneID] == nil)
    }

    @Test func aWindowConstrainsItsAllowedKinds() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let control = makeController(storage: storage)
        let registry = PaneKindRegistry()
        let workspaceID = control.workspace.id
        registry.register(PaneKind(rawValue: "reader"), constrain: workspaceID) { _ in Text("Reader") }
        registry.register(PaneKind(rawValue: "notes"), constrain: workspaceID) { _ in Text("Notes") }
        control.paneKindRegistry = registry

        #expect(control.allowedPaneKinds() == [PaneKind(rawValue: "reader"), PaneKind(rawValue: "notes")])
        registry.unregister(PaneKind(rawValue: "notes"))
        #expect(control.allowedPaneKinds() == [PaneKind(rawValue: "reader")])
    }
}
