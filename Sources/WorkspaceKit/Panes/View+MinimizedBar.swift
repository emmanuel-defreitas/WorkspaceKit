//
//  MinimizedPaneBar.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/25/26.
//
import ActionKit
import WorkspaceCore
import WorkspaceUI
import SwiftUI
/// Floats above the pane content so scrolling and resizing never move the restore buttons.
public struct MinimizedPaneBar: View {
    let tab: WorkspaceTab
    /// The controls each pane's content supplied with `paneControls`, which stand in for
    /// the standard lights. A pane without an entry keeps the standard ones.
    var customControls: [Pane.ID: AnyView]?
    @Environment(WorkspaceController.self) private var controller
    @Environment(\.accessibilityReduceMotion) private var reduceMotion


    public init(tab: WorkspaceTab) {
        self.tab = tab
        self.customControls = nil
    }

    public init(tab: WorkspaceTab, customControls: [Pane.ID: AnyView]) {
        self.tab = tab
        self.customControls = customControls
    }

    public var body: some View {
        if !tab.minimizedPaneIDs.isEmpty {
            HStack(spacing: PaneTheme.gap) {
                ForEach(tab.panes.filter { tab.minimizedPaneIDs.contains($0.id) }) { pane in
                    HStack {
                        Button {
                            controller.showPane(pane.id, inTab: tab.id)
                        } label: {
                            HStack(spacing: 10) {
                                PaneIconView(icon: pane.displayIcon, side: 24)
                                    .foregroundStyle(Color.accentColor)
                                Text(pane.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 16)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .contentShape(PaneTheme.shape)
                        }
                        .buttonStyle(.plain)
                        .pointerStyle(.link)

                        controls(for: pane)
                    }
                    .padding(.trailing, PaneTheme.gap)
                    .glassEffect(.regular.interactive(), in: PaneTheme.shape)
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                    .help("Restore \(pane.title)")
                    .accessibilityLabel("Restore \(pane.title)")
                    .accessibilityIdentifier("workspace.minimized.\(pane.id)")
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        }
    }

    /// The pane's close and zoom lights: its content's own when it supplied some, or the
    /// standard ones. Either way, only the lights that close or zoom the pane are shown.
    private func controls(for pane: Pane) -> some View {
        Group {
            if let controls = customControls, let custom = controls[pane.id] {
                custom
                    .padding(PaneControlTheme.groupInsets)
                    .panelControlGroup()
                    .accessibilityElement(children: .contain)
            } else {
                PaneControlsView(pane: pane, tab: tab)
            }
        }
        .environment(\.paneControlPlacement, .minimizedBar)
        // Restoring the pane always leaves it a neighbour to zoom over.
        .environment(\.canZoom, true)
        .environment(\.isZoomed, false)
        .environment(\.canMinimize, false)
        .environment(\.paneControlActionHandler, PaneControlActionHandler(id: pane.id) { perform($0, on: pane) })
    }

    /// Performs a standard action for a minimized pane, with the standard lights' sounds.
    private func perform(_ action: PaneControlAction, on pane: Pane) {
        switch action {
        case .close:
            WorkspaceAction.closePane.sound.play()
            controller.closePane(pane.id)
        case .expand:
            // A parked pane can't zoom, so it's restored first.
            WorkspaceAction.zoomPane.sound.play()
            controller.showPane(pane.id, inTab: tab.id)
            controller.toggleZoom(pane.id)
        case .minimize:
            break
        }
    }
}
