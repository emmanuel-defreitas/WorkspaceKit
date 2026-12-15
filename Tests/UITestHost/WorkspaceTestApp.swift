//
//  WorkspaceTestApp.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Boutique
import SwiftUI
import WorkspaceCore
import WorkspaceKit

/// An isolated consumer of the package, with collection state owned by the host.
@main
struct WorkspaceTestApp: App {
    @State private var host = HostState()

    var body: some Scene {
        Window("Workspace Tests", id: "workspace") {
            TestContent()
                .environment(host.controller)
                .environment(host.preferences)
                .frame(minWidth: 1000, minHeight: 650)
        }
        .defaultSize(width: 1000, height: 650)
        .commands { PaneCommands(controller: host.controller, preferences: host.preferences) }
        Window("Other Window", id: "other") { Text("Other window active").padding(60) }
    }
}

/// Owns collection state without a package-managed persistence store.
@MainActor @Observable
final class HostState {
    var collection = WorkspaceCollection.starter()
    let preferences: WorkspacePreferences
    var controller: WorkspaceController!

    init() {
        let suite = "WorkspaceKit.UITests"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        preferences = WorkspacePreferences(storage: defaults)
        preferences.$motion.set(.off)
        preferences.$headerVisibility.set(.always)
        preferences.$isSidebarVisible.set(false)
        preferences.$playsSounds.set(false)
        controller = WorkspaceController(preferences: preferences,
            read: { [unowned self] in self.collection }, write: { [unowned self] in self.collection = $0 }
        )
    }
}

/// Exposes window activation alongside the production workspace for UI assertions.
struct TestContent: View {
    @Environment(\.openWindow) private var openWindow
    @Environment(\.appearsActive) private var active
    var body: some View {
        WorkspaceView()
            .toolbar {
                Text(active ? "active" : "inactive").accessibilityIdentifier("window.state")
                Button("Open Other Window") { openWindow(id: "other") }
            }
    }
}
