    //
    //  PaneWindowControls+View.swift
    //  WorkspaceUI
    //
    //  Created by Emmanuel De Freitas on 12/18/26.
    //

import SwiftUI

    /// A pane's window-style controls, sized like the window's own traffic lights.
    ///
    /// At rest they are gray dots; each takes its color and glyph while the pointer is on it.
    /// Clicking the green light toggles the pane's zoom. Dwelling on it opens a window-style
    /// popover over the pane below: the pane's split options in the row marked Split, the
    /// arrange row the consumer hands in, an Expand or Shrink item, and the consumer's
    /// custom slots. The optional yellow light minimizes the pane. The red one closes it.
    ///
    /// - A zoomed pane takes no split or arrange options, so its green light acts as
    ///   Shrink alone and the popover stays closed until the pane is tiled again.
    /// - ``PaneWindowControlsSlot`` is the popover's open row: the app can add any pane options
    ///   it likes there, such as "Move to Workspace 2" or "Open in New Window".
    /// - The red light closes the pane; each action's own closures carry its sounds.
public struct PaneWindowControls: View {
        /// True while the pane fills its tab. Turns the Expand item into Shrink.
    public let isZoomed: Bool
        /// False while the pane can't zoom, as when it's alone in its tab. The green light
        /// then only offers the split and arrange options.
    public let canZoom: Bool
        /// The splits the popover's Split row offers, in order. Empty hides the row.
    public let splits: [PaneSplitOption]
        /// What the popover's Arrange row offers, in order. Empty hides the row.
    public let arrangeOptions: [PaneSplitOption]
        /// Any custom options the app adds below Expand, in order. Empty hides them.
    public let slots: [PaneWindowControlsSlot]
    /// Requests minimization. Omit to hide the yellow light.
    public let onMinimize: (() -> Void)?
    /// Requests a switch between zoom and the tiled layout.
    public let onZoom: () -> Void
    /// Requests removal of this pane from the host.
    public let onClose: () -> Void

    @State private var isMinimizeHovered = false
    @State private var isZoomHovered = false
    @State private var isCloseHovered = false
    @State private var showsPopover = false
    @State private var popoverTask: Task<Void, Never>?

    /// Creates the controls.
    public init(
        isZoomed: Bool,
        canZoom: Bool = true,
        splits: [PaneSplitOption] = [],
        arrangeOptions: [PaneSplitOption] = [],
        slots: [PaneWindowControlsSlot] = [],
        onMinimize: (() -> Void)? = nil,
        onZoom: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.isZoomed = isZoomed
        self.canZoom = canZoom
        self.splits = splits
        self.arrangeOptions = arrangeOptions
        self.slots = slots
        self.onMinimize = onMinimize
        self.onZoom = onZoom
        self.onClose = onClose
    }

    private var showsSplits: Bool { !isZoomed && !splits.isEmpty }
    private var showsArrangeRow: Bool { !isZoomed && !arrangeOptions.isEmpty }
    private var showsZoomLight: Bool {
        canZoom || showsSplits || showsArrangeRow
    }
    private var isPointerOnControls: Bool {
        isMinimizeHovered || isZoomHovered || isCloseHovered
    }

    public var body: some View {
        HStack(spacing: PaneControlTheme.spacing) {
            if let onMinimize {
                Button("Minimize Pane", action: onMinimize)
                    .buttonStyle(.trafficLight(.onHover, role: .minimize))
                    .linkPointer()
                    .onHover { isMinimizeHovered = $0 }
                    .help("Minimize Pane")
                    .accessibilityLabel("Minimize Pane")
            }
            if showsZoomLight {
                zoomLight
            }
            if showsArrangeRow && showsSplits {
                closeLight
            }
        }
        .padding(PaneControlTheme.groupInsets)
        .animation(PaneControlTheme.hoverAnimation, value: isPointerOnControls)
        .onChange(of: isZoomed) { _, zoomed in
                // A zoomed pane takes no split or arrange options,
                //so the popover takes the
                // moment off.
            if zoomed { showsPopover = false }
        }
        .onDisappear { popoverTask?.cancel() }
        .preference(key: PanePopoverPresentedKey.self, value: showsPopover)
        .accessibilityElement(children: .contain)
        .environment(\.isPanelControlGroupHovered, isPointerOnControls)
    }

        // MARK: - Lights

    private var zoomTitle: LocalizedStringKey {
        canZoom ? (isZoomed ? "Shrink Pane" : "Expand Pane") : "Pane Options"
    }

    private var zoomLight: some View {
        Button(zoomTitle) {
            if canZoom {
                popoverTask?.cancel()
                showsPopover = false
                onZoom()
            } else {
                schedulePopover(!showsPopover)
            }
        }
        .buttonStyle(.trafficLight(.onHover, role: .resize(isZoomed)))
            // Stays lit while its popover is open, as the pointer is in there.
        .linkPointer()
        .onHover { setZoomHovered($0) }
        .help(zoomTitle)
        .accessibilityLabel(zoomTitle)
        .popover(isPresented: $showsPopover, arrowEdge: .bottom) {
            popoverContent
        }
    }

    private var closeLight: some View {
        Button("Close Pane") {
            onClose()
        }
        .buttonStyle(.trafficLight(.onHover, role: .close))
        .linkPointer()
        .onHover { isCloseHovered = $0 }
        .help("Close Pane")
        .accessibilityLabel("Close Pane")
    }

        // MARK: - Popover

        /// The pane's window options, shown as a system popover under the green light.
    @ViewBuilder
    private var popoverContent: some View {
        PanePopover(
            splits: splits,
            slots: slots,
            arrangeOptions: arrangeOptions) { onZoom() }
    }

        // MARK: - Popover timing

        /// The green light's hover opens the popover after a small dwell, so sweeping the
        /// pointer across a header doesn't flash it.
    private func setZoomHovered(_ hovering: Bool) {
        isZoomHovered = hovering
        if hovering {
            // A zoomed pane's light acts as Shrink alone, so no popover while zoomed.
            guard showsZoomLight, !isZoomed else { return }
            schedulePopover(true, after: PaneControlTheme.flyoutDwell)
        }
    }

        /// Opens or closes the popover, optionally after a delay; any new schedule replaces the
        /// one in flight.
    private func schedulePopover(_ open: Bool, after delay: Duration? = nil) {
        popoverTask?.cancel()
        popoverTask = Task {
            if let delay {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
            }
            guard isZoomHovered else { return }
            withAnimation(PaneControlTheme.hoverAnimation) { showsPopover = open }
        }
    }
}

    /// One custom item the consumer adds to ``PaneWindowControls``' popover, below Expand.
    ///
    /// ```swift
    /// PaneWindowControlsSlot(
    ///     icon: .moveToWorkspace,
    ///     title: "Open in New Window",
    ///     isEnabled: true
    /// ) { openInNewWindow(pane.id) }
    /// ```
public struct PaneWindowControlsSlot: Identifiable {
        /// What the item's button does, such as the app's move-to-workspace call.
    public let action: () -> Void
        /// The glyph on the item's button.
    public let icon: Icon
        /// What the item is called to VoiceOver, in its tooltip, and on its button.
    public let title: String
        /// False while the app can't do the item now; the item is then dimmed.
    public let isEnabled: Bool

    public var id: String { title }

        /// Creates a custom slot.
    public init(icon: Icon, title: String, isEnabled: Bool = true, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.isEnabled = isEnabled
        self.action = action
    }
}


    /// One way a pane can be split or arranged, offered by ``PaneWindowControls``.
public struct PaneSplitOption: Identifiable {
        /// The glyph on the option's tile, such as a filled right half for Split Right.
    public let icon: Icon
        /// What the option is called to VoiceOver and in its tooltip. Also its identity.
    public let label: String
        /// False while the option can't be taken now; the tile is then dimmed.
    public let isEnabled: Bool
    /// Performs this option when the user selects its tile.
    public let action: () -> Void

    public var id: String { label }

        /// Creates the option.
    public init(icon: Icon, label: String, isEnabled: Bool = true, action: @escaping () -> Void) {
        self.icon = icon
        self.label = label
        self.isEnabled = isEnabled
        self.action = action
    }
}

    /// True while a pane control's popover is open, published up so the pane keeps its
    /// header controls on screen. Without it, an unfocused pane losing hover — the
    /// pointer sits in the popover's own window — would remove the light the popover is
    /// anchored to and take the popover down with it, instead of leaving it to a click
    /// elsewhere.
public struct PanePopoverPresentedKey: PreferenceKey {
    public static let defaultValue = false

    public static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

    /// The options the surrounding pane offers from its zoom light's popover.
    ///
    /// The pane's header publishes them through `\.paneWindowOptions`, so a ``PaneControl``
    /// that keeps the zoom role — whatever its color — inherits the same popover as the
    /// standard green light.
public struct PaneWindowOptions: Equatable {
        /// The splits the popover's Split row offers, in order. Empty hides the row.
    public let splits: [PaneSplitOption]
        /// What the popover's Arrange row offers, in order. Empty hides the row.
    public let arrangeOptions: [PaneSplitOption]
        /// Any custom options the app adds below Expand, in order. Empty hides them.
    public let slots: [PaneWindowControlsSlot]

        /// True when there is nothing for a popover to show.
    public var isEmpty: Bool {
        splits.isEmpty && arrangeOptions.isEmpty && slots.isEmpty
    }

        /// Creates the options.
    public init(
        splits: [PaneSplitOption] = [],
        arrangeOptions: [PaneSplitOption] = [],
        slots: [PaneWindowControlsSlot] = []
    ) {
        self.splits = splits
        self.arrangeOptions = arrangeOptions
        self.slots = slots
    }

        /// Two sets are equal when their options and availability match. The closures are
        /// assumed to follow from the ids, as with `PaneControlActionHandler`, so SwiftUI
        /// can leave the controls that read them alone across header updates.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.splits.elementsEqual(rhs.splits, by: matches)
            && lhs.arrangeOptions.elementsEqual(rhs.arrangeOptions, by: matches)
            && lhs.slots.elementsEqual(rhs.slots) { $0.id == $1.id && $0.isEnabled == $1.isEnabled }
    }

    private static func matches(_ lhs: PaneSplitOption, _ rhs: PaneSplitOption) -> Bool {
        lhs.id == rhs.id && lhs.isEnabled == rhs.isEnabled
    }
}

    // MARK: - Preview

#Preview("Pane window controls") {
    @Previewable @State var isZoomed = false

    VStack(spacing: 24) {
        PaneWindowControls(
            isZoomed: isZoomed,
            splits: [
                PaneSplitOption(icon: .symbol(.insetFilledRighthalfRectangle), label: "Split Right") {},
                PaneSplitOption(icon: .symbol(.insetFilledBottomhalfRectangle), label: "Split Down", isEnabled: false) {},
            ],
            arrangeOptions: [
                PaneSplitOption(icon: .symbol(.arrowTriangleheadSwap), label: "Swap Left") {},
            ],
            slots: [
                PaneWindowControlsSlot(icon: .symbol(.rectangleStack), title: "Move to Workspace 2") {},
            ],
            onMinimize: {},
            onZoom: { isZoomed.toggle() },
            onClose: {}
        )
        PaneWindowControls(isZoomed: false, canZoom: false, onZoom: {}, onClose: {})
        HStack(spacing: PaneControlTheme.spacing) {
            Button("Close") {}.buttonStyle(.trafficLight(role: .close))
            Button("Minimize") {}.buttonStyle(.trafficLight(role: .minimize))
            Button("Zoom") {}.buttonStyle(.trafficLight(role: .resize()))
            Button("Plain") {}.buttonStyle(.trafficLight())
        }
        .panelControlGroup()
    }
    .padding(40)
    .frame(width: 240)
}

#Preview("Popover") {

}
