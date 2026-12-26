//
//  WorkspaceExample.swift
//  Example
//

import Boutique
import WorkspaceCore
import WorkspaceUI
import SwiftUI
import WorkspaceKit

@main
struct ExampleApp: App {
    @State private var preferences: WorkspacePreferences
    @State private var workspace: WorkspaceController
    @State private var samples: SampleLibrary

    init() {
        // Keep the example out of the host's saved workspace domain.
        let defaults = UserDefaults(suiteName: "co.exegia.WorkspaceKit.Example.state")!
        defaults.removePersistentDomain(forName: "co.exegia.WorkspaceKit.Example.state")
        let preferences = WorkspacePreferences(storage: defaults)
        // The kit's own headers: a title on glass while hovered or dragged, centered on the
        // leading pane while the sidebar is closed, and window-style controls. Kept on show
        // so the demo's controls are always at hand; Panes → Pane Headers changes it.
        preferences.$headerVisibility.set(.always)
        _preferences = State(initialValue: preferences)
        let library = SampleLibrary()
        _samples = State(initialValue: library)
        _workspace = State(initialValue: WorkspaceController(
            preferences: preferences,
            read: { library.collection },
            write: { library.collection = $0 }
        ))
    }

    var body: some Scene {
        Window("Lunar Atlas", id: "workspace") {
            DemoView(preferences: preferences, workspace: workspace, samples: samples)
        }
        .defaultSize(width: 1200, height: 760)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .commands {
            PaneCommands(controller: workspace, preferences: preferences)
            DemoCommands(workspace: $workspace, samples: $samples)
        }
    }
}
