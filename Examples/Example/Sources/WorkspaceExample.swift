//
//  WorkspaceExample.swift
//  Example
//

import Boutique
import WorkspaceUI
import SFSymbols
import SwiftUI
import WorkspaceCore
import Combine
import Inject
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
        // The kit's own headers: a title on glass while hovered or dragged, centered on the
        // leading pane while the sidebar is closed, and window-style controls. Kept on show
        // so the demo's controls are always at hand; Panes → Pane Headers changes it.
        preferences.$headerVisibility.set(.always)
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
            // Demo only: the window's own background, border and shadow go while the
            // sidebar is closed, so the panes float on their own.
            .background { WindowChrome(isBare: !preferences.isSidebarVisible) }
            .shadow(
                color: preferences.isSidebarVisible ? .black.opacity(0.2) : .clear,
                radius: preferences.isSidebarVisible ? 20 : 0
            )

            .toolbar {
                ToolbarItem {
                    sidebarButton
                }
                ToolbarItem {
                    ColorModeToggle()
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

    /// The window's material while the sidebar is shown; nothing at all while it's closed,
    /// so the panes sit straight on the desktop.
    @ViewBuilder
    private var workspaceBackground: some View {
        if preferences.isSidebarVisible {
            Rectangle().fill(.regularMaterial)
        } else {
            Color.clear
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

/// Strips the window down to its content while `isBare`: no background, no border, no
/// shadow. The panes then fill the window edge to edge on their own. Demo only: the kit
/// leaves the window to its host.
private struct WindowChrome: NSViewRepresentable {
    let isBare: Bool

    func makeNSView(context: Context) -> WindowChromeView {
        WindowChromeView()
    }

    func updateNSView(_ view: WindowChromeView, context: Context) {
        view.isBare = isBare
    }
}

/// Applies the chrome once it has a window, and again each time `isBare` changes.
private final class WindowChromeView: NSView {
    var isBare = false {
        didSet { apply() }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        apply()
    }

    private func apply() {
        guard let window else { return }
        window.isOpaque = !isBare
        window.backgroundColor = isBare ? .clear : .windowBackgroundColor
        window.hasShadow = !isBare
        window.invalidateShadow()
    }
}

extension ColorScheme {

    static var system: Self {
        #if os(macOS)
        let current: NSAppearance = .currentDrawing()
        if current.name == .darkAqua {
            return .dark
        }
        #endif
        return .light
    }

    var label: String {
        switch self {
            case .dark:
                return "Dark"
            case .light:
                return "Light"
            @unknown default:
                return "System"
        }
    }

    var symbol: SFSymbol {
        switch self {
            case .dark:
                return .moon
            case .light:
                return .sunMax
                @unknown default:
                return .desktopcomputer
        }
    }

}


    // The Control Center appearance toggle: a half-filled circle that spins over to the
    // other mode when clicked. AppKit drives the flip, so SwiftUI environment colors
    // follow it too.

public struct ColorModeToggle: View {

        // Tracks whether the user pinned the window to the opposite appearance.
    @State private var appOverridesAppearance = false
    @State private var selectedMode: ColorScheme?
    @Environment(\.colorScheme) private var colorScheme
    @State private var showModePicker: Bool = false

    private var usingSystemAppearance: Bool {
        selectedMode == nil
    }

    private func isSelected(_ scheme: ColorScheme) -> Bool {
         usingSystemAppearance ? colorScheme == scheme : selectedMode == scheme
    }

    public var body: some View {


        Button("", symbol: usingSystemAppearance ? .circleLefthalfFilled : .circleRighthalfFilled) {
            showModePicker = true
        }
        .symbolEffect(.bounce, options: .nonRepeating,  value: appOverridesAppearance)
        .symbolVariant(.fill)
        .accessibilityLabel("Switch Appearance")
        .help("Switch Appearance")
        .pointerStyle(.link)
        .tint(.primary)
        .popover(isPresented: $showModePicker, arrowEdge: .bottom) {

            HStack {
                    ForEach(ColorScheme.allCases, id: \.self) { item in
                        modeButton(for: item)
                            .buttonBorderShape(.circle)
                    }
                }
                .padding(8)
        }
    }

    /// One appearance option in the picker; the selected one is drawn prominent.
    /// `.borderedProminent` and `.automatic` are different style types, so they
    /// can't share a ternary and are applied on separate branches.
    @ViewBuilder
    private func modeButton(for scheme: ColorScheme) -> some View {
        let button = Button {
            guard selectedMode != scheme else { return }
            selectedMode = scheme
        } label: {
            VStack {
                Image(symbol: scheme.symbol)
                    .font(.title)
                    .symbolVariant(.circle)
                    .symbolVariant(isSelected(scheme) ? .fill : .none)
            }
            .fontWeight(.bold)
        }

        if isSelected(scheme) {
            button.buttonStyle(.borderedProminent)
                .tint(.primary)
        } else {
            button.buttonStyle(.automatic)
        }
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
        // Clear of the kit's header strip along the pane's top edge.
        .padding(.top, PaneTheme.headerHeight)
        .padding(SidebarTheme.contentInset)
        .accessibilityElement(children: .contain)
        .enableInjection()
    }
}
