//
//  WorkspaceExample.swift
//  Example
//

import Boutique
import WorkspaceUI
import SFSymbols
import SwiftUI
import WorkspaceCore
import WorkspaceKit

@main
struct ExampleApp: App {
    @State private var preferences: WorkspacePreferences
    @State private var workspace: WorkspaceController

    init() {
        // Keep the example out of the host's saved workspace domain.
        let defaults = UserDefaults(suiteName: "co.exegia.WorkspaceKit.Example.state")!
        defaults.removePersistentDomain(forName: "co.exegia.WorkspaceKit.Example.state")
        let preferences = WorkspacePreferences(storage: defaults)
        _preferences = State(initialValue: preferences)
        _workspace = State(initialValue: WorkspaceController(preferences: preferences, storage: defaults))
    }

    var body: some Scene {
        Window("Example", id: "workspace") {
            WorkspaceView { pane in
                // The stable pane ID is where the host keys document state.
                PaneDocument(pane: pane)

            }
            .ignoresSafeArea(.toolbar)
            .environment(workspace)
            .environment(preferences)
            .focusable(false)
            .frame(minWidth: 900, minHeight: 560)
            .containerBackground(.background, for: .window)
            .toolbar {
                ToolbarItem {
                    sidebarButton
                }
            }

        }
        .defaultSize(width: 1080, height: 680)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)

        .commands {
            PaneCommands(controller: workspace, preferences: preferences)
        }

    }

    /// The toggle beside the sections, or alone when the workspace has no panes yet.
    private var sidebarButton: some View {
            Button {
                WorkspaceAction.closePane.sound.play()
                preferences.$isSidebarVisible.toggle()
            } label: {
                Image(systemName: "sidebar.leading")
            }
            .accessibilityLabel("Hide Sidebar")
            .help("Hide Sidebar")
            .buttonBorderShape(.circle)
            .pointerStyle(.link)
        }
}

private struct PaneDocument: View {
    let pane: Pane

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(pane.title).font(.system(size: 20, weight: .semibold))
                if let description = pane.description {
                    Text(description).foregroundStyle(.secondary)
                }
            }
            Text("Pane ID: \(pane.id.uuidString)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.secondary)
            Divider()
            Spacer()
            Text("Split this pane from Panes → Split Right,")
            Text("then drag its divider or double-click it to balance.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, PaneTheme.headerHeight)
        .padding(SidebarTheme.contentInset)
        .accessibilityElement(children: .combine)
    }
}
