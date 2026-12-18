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
        // The example draws its own pane headers (a title that can center, and
        // window-style controls), so the kit's headers take the run off here.
        preferences.$headerVisibility.set(.hidden)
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

    /// The window's material, animated as the sidebar appears and disappears.
    @ViewBuilder
    private var workspaceBackground: some View {
        if preferences.isSidebarVisible {
            Rectangle().fill(.regularMaterial)
        } else {
            WindowCanvas()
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

/// The canvas the workspace sits on. While the sidebar is closed the panes fill the
/// window edge to edge, so the canvas takes the panes' own surface color, and nothing
/// of the window's border or shadow shows through the gaps between them.
private struct WindowCanvas: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Rectangle().fill(PaneTheme.surfaceColor(for: colorScheme))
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
        .padding(.top, PaneTheme.headerHeight)
        .padding(SidebarTheme.contentInset)
        .overlay(alignment: .top) {
            PaneTitleBar(pane: pane)
        }
        .accessibilityElement(children: .contain)
        .enableInjection()
    }
}

/// The example's own pane header: the pane's title, and its window-style controls at the
/// trailing edge. While the pane leads the workspace and the sidebar is closed, the
/// window's traffic lights and toolbar share the header's leading corner, so the title
/// moves to its middle for the while.
private struct PaneTitleBar: View {
    @Environment(WorkspaceController.self) private var controller
    @Environment(WorkspacePreferences.self) private var preferences

    let pane: Pane

    private var tab: WorkspaceTab? { controller.selectedTab }

    var body: some View {
        ZStack {
            title
                .frame(maxWidth: .infinity, alignment: centersTitle ? .center : .leading)
            HStack {
                Spacer(minLength: 0)
                if let tab {
                    PaneTrafficLights(pane: pane, tab: tab)
                }
            }
        }
        .padding(.horizontal, PaneTheme.headerInset * 0.5)
        .frame(height: PaneTheme.headerHeight)
    }

    private var centersTitle: Bool {
        isTopLeading && !preferences.isSidebarVisible
    }

    /// True while the pane sits at the very top-leading of the workspace's layout.
    private var isTopLeading: Bool {
        guard let frame = tab?.layout.unitFrames()[pane.id] else { return false }
        return abs(frame.minX) < 0.001 && abs(frame.minY) < 0.001
    }

    private var title: some View {
        HStack(spacing: PaneTheme.headerTitleSpacing) {
            Image(systemName: pane.displayIcon.symbol)
                .font(.system(size: PaneTheme.iconSide))
                .foregroundStyle(.secondary)
            Text(pane.title)
                .font(.body)
                .fontWeight(.semibold)
                .lineLimit(1)
        }
    }
}

/// The pane's window-style controls, sized like the window's own traffic lights. At rest
/// they are gray dots and their colors come up on hover. The green one zooms the pane in
/// and out, and offers the splits in a popover while the pointer is over it; the red one
/// closes the pane.
private struct PaneTrafficLights: View {
    @Environment(WorkspaceController.self) private var controller

    let pane: Pane
    let tab: WorkspaceTab

    /// Size and spacing of the window's own traffic lights.
    private static let beadSide: CGFloat = 12
    private static let beadSpacing: CGFloat = 7

    /// The colors the lights wear while they're lit, like the window's controls.
    private static let zoomColor = Color(red: 40.0 / 255.0, green: 200.0 / 255.0, blue: 64.0 / 255.0)
    private static let closeColor = Color(red: 255.0 / 255.0, green: 95.0 / 255.0, blue: 87.0 / 255.0)
    /// What a light wears at rest: a quiet gray, as on an inactive window.
    private static let restingColor = Color.primary.opacity(0.28)

    @State private var isZoomHovered = false
    @State private var isCloseHovered = false
    @State private var isSplitPopoverHovered = false
    @State private var showsSplitPopover = false
    @State private var popoverTask: Task<Void, Never>?

    private var isZoomed: Bool { tab.zoomedPaneID == pane.id }
    private var isZoomLit: Bool { isZoomHovered || showsSplitPopover }
    private var isHoveringControls: Bool {
        isZoomHovered || isCloseHovered || isSplitPopoverHovered
    }

    var body: some View {
        HStack(spacing: Self.beadSpacing) {
            if tab.canZoom {
                zoomLight
            }
            closeLight
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background {
            Capsule(style: .continuous)
                .fill(Color.primary.opacity(0.08))
                .opacity(isHoveringControls ? 1 : 0)
        }
        .overlay(alignment: .topLeading) {
            splitPopover
        }
        .onChange(of: isZoomed) { _, zoomed in
            // A zoomed pane offers no splits, so the popover takes the moment off.
            if zoomed { scheduleSplitPopover(false) }
        }
        .onDisappear { popoverTask?.cancel() }
    }

    // MARK: - Lights

    private var zoomLight: some View {
        Button {
            WorkspaceAction.zoomPane.sound.play()
            controller.toggleZoom(pane.id)
            scheduleSplitPopover(false)
        } label: {
            bead(lit: isZoomLit, color: Self.zoomColor, glyph: (isZoomed ? Icon.restoreLayout : Icon.zoomPane).symbol)
        }
        .buttonStyle(.plain)
        .pointerStyle(.link)
        .onHover { setZoomHovered($0) }
        .help(isZoomed ? "Restore Layout" : "Zoom Pane")
        .accessibilityLabel(isZoomed ? "Restore Layout" : "Zoom Pane")
    }

    private var closeLight: some View {
        Button {
            WorkspaceAction.closePane.sound.play()
            controller.closePane(pane.id)
        } label: {
            bead(lit: isCloseHovered, color: Self.closeColor, glyph: Icon.close.symbol)
        }
        .buttonStyle(.plain)
        .pointerStyle(.link)
        .onHover { hovering in
            withAnimation(PaneTheme.hoverAnimation) { isCloseHovered = hovering }
        }
        .help("Close Pane")
        .accessibilityLabel("Close Pane")
    }

    /// One traffic light: a bead with its glyph while lit, over a wider hit area.
    private func bead(lit: Bool, color: Color, glyph: String) -> some View {
        ZStack {
            Circle()
                .fill(lit ? color : Self.restingColor)
            if lit {
                Image(systemName: glyph)
                    .font(.system(size: 6.5, weight: .bold))
                    .foregroundStyle(.black.opacity(0.5))
            }
        }
        .frame(width: Self.beadSide, height: Self.beadSide)
        .frame(width: Self.beadSide + 4, height: Self.beadSide + 4)
        .contentShape(Rectangle())
    }

    // MARK: - Split popover

    /// The splits the green light offers while hovered, pinned below it.
    private var splitPopover: some View {
        Group {
            if showsSplitPopover, !isZoomed {
                HStack(spacing: 2) {
                    splitOption(.right, symbol: Icon.splitColumns)
                    splitOption(.bottom, symbol: Icon.splitRows)
                }
                .padding(3)
                .background {
                    Capsule(style: .continuous)
                        .fill(.regularMaterial)
                        .strokeBorder(Color.primary.opacity(0.15), lineWidth: 0.5)
                }
                .shadow(color: .black.opacity(0.22), radius: 7, y: 2)
                .fixedSize()
                .offset(y: 30)
                .zIndex(1)
                .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .top)))
                .onHover { hovering in
                    withAnimation(PaneTheme.hoverAnimation) { isSplitPopoverHovered = hovering }
                    if hovering {
                        scheduleSplitPopover(true)
                    } else {
                        scheduleSplitPopover(false, after: .milliseconds(160))
                    }
                }
                .accessibilityElement(children: .contain)
            }
        }
    }

    /// A split button of the popover: columns stand for right, rows for down.
    private func splitOption(_ edge: PaneEdge, symbol: Icon) -> some View {
        let fits = controller.canSplit(pane.id, toward: edge)
        return Button {
            WorkspaceAction.split(edge).sound.play()
            controller.splitPane(pane.id, toward: edge)
            scheduleSplitPopover(false)
        } label: {
            Image(systemName: symbol.symbol)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.primary)
                .frame(width: 26, height: 20)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!fits)
        .opacity(fits ? 1 : 0.35)
        .pointerStyle(.link)
        .help(WorkspaceAction.split(edge).title)
        .accessibilityLabel(WorkspaceAction.split(edge).title)
    }

    // MARK: - Popover timing

    /// The light's hover opens the popover after a small dwell, so sweeping the pointer
    /// across the header doesn't flash it; leaving hides it after a beat, so the pointer
    /// can travel into the popover.
    private func setZoomHovered(_ hovering: Bool) {
        withAnimation(PaneTheme.hoverAnimation) { isZoomHovered = hovering }
        if hovering {
            guard !isZoomed else { return }
            scheduleSplitPopover(true, after: .milliseconds(120))
        } else {
            scheduleSplitPopover(false, after: .milliseconds(160))
        }
    }

    /// Opens or closes the popover, optionally after a delay; any new schedule replaces
    /// the one in flight.
    private func scheduleSplitPopover(_ open: Bool, after delay: Duration? = nil) {
        popoverTask?.cancel()
        popoverTask = Task {
            if let delay {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
            }
            withAnimation(PaneTheme.hoverAnimation) { showsSplitPopover = open }
        }
    }
}
