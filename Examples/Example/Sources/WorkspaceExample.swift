//
//  WorkspaceExample.swift
//  Example
//

import Boutique
import WorkspaceUI
import SFSymbols
import SwiftUI
import WorkspaceCore
import Inject
import WorkspaceKit
import WorkspaceUI

@main
struct ExampleApp: App {
    @State private var preferences: WorkspacePreferences
    @State private var workspace: WorkspaceController

    // Tracks whether the user pinned the window to the opposite appearance.
    @State private var appOverridesAppearance = false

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

            .containerBackground(for: .window) {
                workspaceBackground
            }
            .shadow(
                color: preferences.isSidebarVisible ? .black.opacity(0.2) : .clear,
                radius: preferences.isSidebarVisible ? 20 : 0
            )

            .toolbar {
                ToolbarItem {
                    sidebarButton
                }
                ToolbarItem {
                    colorModeToggle
                }
            }
            .toolbarBackground(.hidden)
        }
        .defaultSize(width: 1080, height: 680)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)

        .commands {
            PaneCommands(controller: workspace, preferences: preferences)
        }

    }

    /// The window's material, animated as the sidebar appears and disappears.
    @ViewBuilder
    private var workspaceBackground: some View {
        if preferences.isSidebarVisible {
            Rectangle().fill(.regularMaterial)
        } else {
            Rectangle().fill(.clear)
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

    // Mirrors the Control Center Dark Mode toggle: a half-filled circle that flips the
    // window appearance. AppKit drives it, so SwiftUI environment colors follow it too.
    private var colorModeToggle: some View {
        Button {
            let app = NSApplication.shared
            let isDark = app.effectiveAppearance.name == NSAppearance.Name.darkAqua
            withAnimation(.easeInOut(duration: 0.2)) { appOverridesAppearance.toggle() }
            app.appearance = NSAppearance(named: isDark ? .aqua : .darkAqua)
        } label: {
            Image(systemName: "circle.lefthalf.filled")
                .symbolColorRenderingMode(.flat)
                .rotationEffect(.degrees(appOverridesAppearance ? 180 : 0))
        }
        .accessibilityLabel(appOverridesAppearance ? "Switch to Dark Mode" : "Switch to Light Mode")
        .buttonBorderShape(.circle)
        .buttonStyle(.borderedProminent)
        .tint(appOverridesAppearance ? Color.primary : Color.primary.opacity(0.35))
        .pointerStyle(.link)
    }
}

private struct PaneDocument: View {
    @ObserveInjection var inject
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
        .enableInjection()
    }
}
