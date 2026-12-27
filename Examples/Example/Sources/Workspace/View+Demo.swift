//
//  Demo+View.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/25/26.
//

import AppKit
import Boutique
import WorkspaceCore
import WorkspaceUI
import SwiftUI
import WorkspaceKit

public struct DemoView: View {

    /// Owned by the app, so the window and the menu commands act on the same workspace.
    let preferences: WorkspacePreferences
    let workspace: WorkspaceController
    let samples: SampleLibrary
    @State private var selectedMode: ColorScheme?

    public var body: some View {
        WorkspaceView(samples) { library, pane in
            SamplePane(library: library, pane: pane)
                .paneControls {
                    PaneControl(.accent, action: .minimize)
                    PaneControl(.accent, action: .expand)
                    PaneControl(action: .close)
                }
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
                .menuIndicator(.visible)
                .help("Switch Appearance")
            }
        }
        // Set on the app, since `preferredColorScheme(nil)` keeps the last explicit choice:
        // going from Light back to System in dark mode left every document white.
        .onChange(of: selectedMode, initial: true) { _, mode in
            NSApp.appearance = mode.flatMap { NSAppearance(named: $0 == .dark ? .darkAqua : .aqua) }
        }
    }
}
