//
//  WorkspaceExample.swift
//  Example
//

import Boutique
import WorkspaceCore
import WorkspaceUI
import SFSymbols
import SwiftUI
import WorkspaceCore
import Combine
import Inject
import WorkspaceKit
import WindowSceneReader

@available(anyAppleOS 27.0, *)
@main
struct ExampleApp: App {
    @State private var preferences: WorkspacePreferences
    @State private var workspace: WorkspaceController

    @State private var appOverridesAppearance = false
    @State private var selectedMode: ColorScheme?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isDragging) private var isDragging
    @State private var showModePicker: Bool = false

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
            .padding(preferences.isSidebarVisible ? 0 : 8)
            .focusEffectDisabled()
            .ignoresSafeArea(.toolbar)
            .environment(workspace)
            .environment(preferences)
            .frame(minWidth: 900, minHeight: 560)
            .containerBackground(.thinMaterial, for: .window)
            // Demo only: the window's own background, border and shadow go while the
            // sidebar is closed, so the panes float on their own.
            //.background { WindowChrome(isBare: !preferences.isSidebarVisible, canDragPane: !isDragging) }
            .toolbar {
                ToolbarItem(id: "uyguty", placement: .navigation) {
                    sidebarButton
                }
                if !showModePicker {
                    ToolbarItem(id: "toggle") {
                        colorSchemeButton
                    }
                }

                if showModePicker {
                    ToolbarItem(id: "light") {
                        lightModeButton
                    }

                    ToolbarItem(id: "darrk") {
                        darkModeButton
                    }
                }
            }
            .preferredColorScheme(selectedMode)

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

/// Strips the window down to its content while `isBare`: no background, no border, no
/// shadow. The panes then fill the window edge to edge on their own. Demo only: the kit
/// leaves the window to its host.
private struct WindowChrome: NSViewRepresentable {
    let isBare: Bool
    let canDragPane: Bool

    init(isBare: Bool, canDragPane: Bool) {
        self.isBare = isBare
        self.canDragPane = canDragPane
    }

    func makeNSView(context: Context) -> WindowChromeView {
        WindowChromeView()
    }

    func updateNSView(_ view: WindowChromeView, context: Context) {
        view.isBare = isBare
        view.canDragPane = canDragPane
    }
}

/// Applies the chrome once it has a window, and again each time `isBare` changes.
private final class WindowChromeView: NSView {
    var isBare = false {
        didSet { apply() }
    }
    var canDragPane: Bool = true

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        apply()
    }

    private func apply() {
        guard let window else { return }
    //    window.isMovableByWindowBackground = canDragPane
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

@available(anyAppleOS 27.0, *)
extension ExampleApp {
    @ViewBuilder var colorSchemeButton: some View {
        Button("", symbol: symbol) {
            if showModePicker {
                selectedMode = nil
                showModePicker = false
                return
            }
            showModePicker = true
        }
        .symbolEffect(.bounce, options: .nonRepeating,  value: appOverridesAppearance)
        .symbolVariant(.fill)
        .accessibilityLabel("Switch Appearance")
        .help("Switch Appearance")
        .pointerStyle(.link)
        .tint(.primary)
    }

    @ViewBuilder func modeButton(_ colorScheme: ColorScheme) -> some View {
        let isSelected = self.isSelected(colorScheme)
        let _symbol: SFSymbol = colorScheme == .dark ? .moon : .sunMax
        Button("" ,  symbol: _symbol) {
            selectedMode = colorScheme
            showModePicker = false
        }
        .pointerStyle(.link)
        .buttonStyle(isSelected ? .any(.borderedProminent) : .any(.accessoryBar))
      ///  .tint(Color(.labelColor))
    }

    @ViewBuilder var lightModeButton: some View {
        Button("", symbol: .sunMax) {
            selectedMode = .light
            showModePicker = false
        }
        .pointerStyle(.link)
        .tint(.primary)
    }

    @ViewBuilder var darkModeButton: some View {
        Button("", symbol: .moon) {
            selectedMode = .dark
            showModePicker = false
        }
        .pointerStyle(.link)

        .tint(.primary)
    }

    var usingSystemAppearance: Bool {
        selectedMode == nil
    }

    func isSelected(_ scheme: ColorScheme) -> Bool {
        usingSystemAppearance ? colorScheme == scheme : selectedMode == scheme
    }

    private var symbol: SFSymbol {
        guard showModePicker else { return .circleLefthalfFilled }
        return .macbook
    }
}


private struct PaneDocument: View {
    @ObserveInjection var inject
    let pane: Pane

    var body: some View {
        ViewThatFits(in: .vertical) {
            document
            ScrollView { document }
                .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.top, PaneTheme.headerHeight)
        .enableInjection()
    }

    private var document: some View {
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
        .padding(SidebarTheme.contentInset * 2)
        .accessibilityElement(children: .combine)
    }
}
