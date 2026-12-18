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
/// The green light zooms the pane in and out, and offers the ``PaneSplitOption``s in a
/// flyout under it while the pointer rests on it. The red one closes the pane.
///
/// ```swift
/// PaneWindowControls(
///     isZoomed: isZoomed,
///     canZoom: tab.panes.count > 1,
///     splits: [
///         PaneSplitOption(icon: .symbol(.rectangleSplit2x1), label: "Split Right") { splitRight() },
///         PaneSplitOption(icon: .symbol(.rectangleSplit1x2), label: "Split Down") { splitDown() },
///     ],
///     onZoom: { toggleZoom() },
///     onClose: { close() }
/// )
/// ```
///
/// - The flyout opens after a short dwell, so sweeping the pointer across a header doesn't
///   flash it, and lingers a beat after the pointer leaves, so it can travel into the flyout.
/// - A zoomed pane offers no splits, so the flyout stays closed while `isZoomed`.
/// - The controls play no sounds of their own: the closures handed in do.
public struct PaneWindowControls: View {
    /// True while the pane fills its tab. Reverses the green light's arrows.
    public let isZoomed: Bool
    /// False while the pane can't zoom, as when it's alone in its tab. The green light then
    /// only offers the splits, and clicking it opens them.
    public let canZoom: Bool
    /// What the green light offers, in order. Empty hides the flyout.
    public let splits: [PaneSplitOption]
    public let onZoom: () -> Void
    public let onClose: () -> Void

    @State private var isZoomHovered = false
    @State private var isCloseHovered = false
    @State private var isFlyoutHovered = false
    @State private var showsFlyout = false
    @State private var flyoutTask: Task<Void, Never>?

    /// Creates the controls.
    public init(
        isZoomed: Bool,
        canZoom: Bool = true,
        splits: [PaneSplitOption] = [],
        onZoom: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.isZoomed = isZoomed
        self.canZoom = canZoom
        self.splits = splits
        self.onZoom = onZoom
        self.onClose = onClose
    }

    private var offersSplits: Bool { !isZoomed && !splits.isEmpty }
    private var showsZoomLight: Bool { canZoom || offersSplits }
    private var isPointerOnControls: Bool { isZoomHovered || isCloseHovered || isFlyoutHovered }

    public var body: some View {
        HStack(spacing: PaneControlTheme.spacing) {
            if showsZoomLight {
                zoomLight
            }
            closeLight
        }
        .padding(PaneControlTheme.groupInsets)
        .background {
            Capsule(style: .continuous)
                .fill(PaneControlTheme.groupFill)
                .opacity(isPointerOnControls ? 1 : 0)
        }
        .animation(PaneControlTheme.hoverAnimation, value: isPointerOnControls)
        .overlay(alignment: .bottomTrailing) {
            // Laid out below the lights by its alignment guide rather than an offset, so
            // its hit area sits where it's drawn and the lights above keep their hover.
            flyout
                .alignmentGuide(.bottom) { $0[.top] - PaneControlTheme.flyoutGap }
        }
        .onChange(of: isZoomed) { _, zoomed in
            // A zoomed pane offers no splits, so the flyout takes the moment off.
            if zoomed { scheduleFlyout(false) }
        }
        .onDisappear { flyoutTask?.cancel() }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Lights

    private var zoomTitle: LocalizedStringKey {
        if !canZoom { return "Split Pane" }
        return isZoomed ? "Restore Layout" : "Zoom Pane"
    }

    private var zoomLight: some View {
        Button(zoomTitle) {
            if canZoom {
                onZoom()
                scheduleFlyout(false)
            } else {
                scheduleFlyout(!showsFlyout)
            }
        }
        .buttonStyle(.trafficLight(.onHover, role: .resize, isExpanded: isZoomed))
        // Stays lit while its flyout is open, as the pointer is in there.
        .environment(\.isPanelControlGroupHovered, showsFlyout)
        .linkPointer()
        .onHover { setZoomHovered($0) }
        .help(zoomTitle)
        .accessibilityLabel(zoomTitle)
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

    // MARK: - Flyout

    /// The splits the green light offers while hovered, pinned below the controls.
    @ViewBuilder
    private var flyout: some View {
        if showsFlyout, offersSplits {
            HStack(spacing: 2) {
                ForEach(splits) { option in
                    splitButton(option)
                }
            }
            .padding(3)
            .background {
                Capsule(style: .continuous)
                    .fill(.regularMaterial)
                    .strokeBorder(PaneControlTheme.flyoutStroke, lineWidth: 0.5)
            }
            .shadow(color: PaneControlTheme.flyoutShadow, radius: 7, y: 2)
            .fixedSize()
            .zIndex(1)
            .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .top)))
            .onHover { hovering in
                isFlyoutHovered = hovering
                if hovering {
                    scheduleFlyout(true)
                } else {
                    scheduleFlyout(false, after: PaneControlTheme.flyoutLinger)
                }
            }
            .accessibilityElement(children: .contain)
        }
    }

    /// One split of the flyout. It closes the flyout once chosen.
    private func splitButton(_ option: PaneSplitOption) -> some View {
        Button {
            option.action()
            scheduleFlyout(false)
        } label: {
            Image(systemName: option.icon.name)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.primary)
                .frame(width: 26, height: 20)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!option.isEnabled)
        .opacity(option.isEnabled ? 1 : 0.35)
        .linkPointer()
        .help(option.label)
        .accessibilityLabel(option.label)
    }

    // MARK: - Flyout timing

    /// The green light's hover opens the flyout after a small dwell; leaving hides it after a
    /// beat, so the pointer can travel into the flyout.
    private func setZoomHovered(_ hovering: Bool) {
        isZoomHovered = hovering
        if hovering {
            guard offersSplits else { return }
            scheduleFlyout(true, after: PaneControlTheme.flyoutDwell)
        } else {
            scheduleFlyout(false, after: PaneControlTheme.flyoutLinger)
        }
    }

    /// Opens or closes the flyout, optionally after a delay; any new schedule replaces the
    /// one in flight.
    private func scheduleFlyout(_ open: Bool, after delay: Duration? = nil) {
        flyoutTask?.cancel()
        flyoutTask = Task {
            if let delay {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
            }
            withAnimation(PaneControlTheme.hoverAnimation) { showsFlyout = open }
        }
    }
}

/// One way a pane can be split, offered by ``PaneWindowControls``' green light.
public struct PaneSplitOption: Identifiable {
    /// The glyph on the option's button, such as two columns for Split Right.
    public let icon: Icon
    /// What the option is called to VoiceOver and in its tooltip. Also its identity.
    public let label: String
    /// False while a new pane wouldn't fit on that side; the option is then dimmed.
    public let isEnabled: Bool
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

// MARK: - Preview

#Preview("Pane window controls") {
    @Previewable @State var isZoomed = false

    VStack(spacing: 24) {
        PaneWindowControls(
            isZoomed: isZoomed,
            splits: [
                PaneSplitOption(icon: .symbol(.rectangleSplit2x1), label: "Split Right") {},
                PaneSplitOption(icon: .symbol(.rectangleSplit1x2), label: "Split Down", isEnabled: false) {},
            ],
            onZoom: { isZoomed.toggle() },
            onClose: {}
        )
        PaneWindowControls(isZoomed: false, canZoom: false, onZoom: {}, onClose: {})
        HStack(spacing: PaneControlTheme.spacing) {
            Button("Close") {}.buttonStyle(.trafficLight(role: .close))
            Button("Minimize") {}.buttonStyle(.trafficLight(role: .minimize))
            Button("Zoom") {}.buttonStyle(.trafficLight(role: .resize))
            Button("Plain") {}.buttonStyle(.trafficLight())
        }
        .panelControlGroup()
    }
    .padding(40)
    .frame(width: 240)
}
