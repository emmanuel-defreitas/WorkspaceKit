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

    @State private var selectedMode: ColorScheme?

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
            WorkspaceView(samples) { library, pane in
                SamplePane(library: library, pane: pane)
                    .padding(.top, preferences.headerVisibility == .hidden ? 0 : PaneTheme.headerHeight)
            }
            .padding(preferences.isSidebarVisible ? 0 : 8)
            .focusEffectDisabled()
            .ignoresSafeArea(.toolbar)
            .environment(workspace)
            .environment(preferences)
            .frame(minWidth: 900, minHeight: 560)
            .containerBackground(.thinMaterial, for: .window)
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button(preferences.isSidebarVisible ? "Hide Sidebar" : "Show Sidebar",
                           systemImage: "sidebar.leading") {
                        workspace.toggleSidebar()
                    }
                    .help("Toggle Sidebar")
                }
                ToolbarItem {
                    Menu("Appearance", systemImage: "circle.lefthalf.filled") {
                        Picker("Appearance", selection: $selectedMode) {
                            Text("System").tag(nil as ColorScheme?)
                            Text("Light").tag(ColorScheme.light)
                            Text("Dark").tag(ColorScheme.dark)
                        }
                        .pickerStyle(.inline)
                    }
                    .menuIndicator(.hidden)
                    .help("Switch Appearance")
                }
            }
            .preferredColorScheme(selectedMode)
        }
        .defaultSize(width: 1200, height: 760)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .commands {
            PaneCommands(controller: workspace, preferences: preferences)
            CommandMenu("Samples") {
                ForEach(Sample.allCases, id: \.self) { sample in
                    Button("Open " + sample.rawValue) {
                        samples.open(sample, in: workspace)
                    }
                    .disabled(!workspace.canSplit(toward: .right))
                }
            }
        }
    }
}
