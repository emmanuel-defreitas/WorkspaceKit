//
//  Pane+ControlButton.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/25/26.
//

import SwiftUI

/// One window-style light for a pane's header, with an action of its own.
///
/// The role decides the light's color and glyph; the action is whatever the app wants the
/// light to do. Use it inside `paneControls` to replace a pane's standard lights:
///
/// ```swift
/// content
///     .paneControls {
///         PaneControl(.minimize) { stash(pane) }
///         PaneControl(.close) { close(pane) }
///     }
/// ```
///
/// A light can also take one of the pane's standard actions, which the pane's header
/// performs for it. The role then follows the action unless you give one:
///
/// ```swift
/// content
///     .paneControls {
///         PaneControl(action: .minimize)
///         PaneControl("Fill Tab", action: .expand)
///         PaneControl(.accent, "Pin Pane") { pin(pane) }
///         PaneControl(.close, "Discard", action: .close)
///     }
/// ```
///
/// - A light without a title takes its role's name, such as "Close Pane".
/// - A light with a standard action is dimmed while the pane can't take it, such as
///   Expand on a pane alone in its tab, and anywhere outside a pane's header.
/// - A `resize` light reverses its arrows while the surrounding pane is zoomed.
/// - A light in the zoom role inherits the standard green light's popover, whatever its
///   color: clicking it expands or shrinks the pane, and dwelling on it opens the pane's
///   split and arrange options from `\.paneWindowOptions`.
/// - While the pane is minimized, its lights move to the floating bar, which keeps only
///   those that close or zoom the pane. An Expand light there restores the pane zoomed.
public struct PaneControl: View {
    private let role: PaneControlButtonRole
    private let title: LocalizedStringKey?
    private let highlight: PaneControlHighlight
    private let icon: Icon?
    private let behavior: Behavior

    /// What a click does: the app's own closure, or a standard action left to the header.
    private enum Behavior {
        case custom(() -> Void)
        case preset(PaneControlAction)
    }

    /// Set by the pane's header, so a `resize` light knows which way its arrows point.
    @Environment(\.isZoomed) private var isZoomed
    @Environment(\.canZoom) private var canZoom
    @Environment(\.canMinimize) private var canMinimize
    /// Performs standard actions for the surrounding pane. `nil` outside a pane's header.
    @Environment(\.paneControlActionHandler) private var performPreset
    /// Where the light is shown. The minimized bar keeps only the close and zoom lights.
    @Environment(\.paneControlPlacement) private var placement
    /// The pane's split, arrange and custom options, inherited by a light in the zoom role.
    @Environment(\.paneWindowOptions) private var windowOptions

    @State private var isHovered = false
    @State private var showsPopover = false
    @State private var popoverTask: Task<Void, Never>?

    /// Creates a light.
    ///
    /// - Parameters:
    ///   - role: What the light stands for, which decides its color and glyph.
    ///   - title: What the light is called to VoiceOver and in its tooltip. `nil` takes
    ///     the role's name.
    ///   - highlight: When the light takes its color. Gray at rest by default, like the
    ///     pane's standard lights.
    ///   - icon: Stands in for the role's glyph. `nil` takes the role's glyph.
    ///   - action: What the light does when clicked.
    public init(
        _ role: PaneControlButtonRole = .none,
        _ title: LocalizedStringKey? = nil,
        highlight: PaneControlHighlight = .onHover,
        icon: Icon? = nil,
        action: @escaping () -> Void
    ) {
        self.role = role
        self.title = title
        self.highlight = highlight
        self.icon = icon
        self.behavior = .custom(action)
    }

    /// Creates a light that performs one of the pane's standard actions.
    ///
    /// - Parameters:
    ///   - role: What the light stands for. `nil` takes the action's own role, such as
    ///     the red close light for ``PaneControlAction/close``.
    ///   - title: What the light is called to VoiceOver and in its tooltip. `nil` takes
    ///     the role's name.
    ///   - highlight: When the light takes its color.
    ///   - icon: Stands in for the role's glyph. `nil` takes the role's glyph.
    ///   - action: The standard action the pane's header performs when the light is clicked.
    public init(
        _ role: PaneControlButtonRole? = nil,
        _ title: LocalizedStringKey? = nil,
        highlight: PaneControlHighlight = .onHover,
        icon: Icon? = nil,
        action: PaneControlAction
    ) {
        self.role = role ?? action.role
        self.title = title
        self.highlight = highlight
        self.icon = icon
        self.behavior = .preset(action)
    }

    /// Creates a titled light that performs one of the pane's standard actions, in the
    /// action's own role.
    public init(
        _ title: LocalizedStringKey,
        highlight: PaneControlHighlight = .onHover,
        icon: Icon? = nil,
        action: PaneControlAction
    ) {
        self.init(action.role, title, highlight: highlight, icon: icon, action: action)
    }

    public var body: some View {
        if isShown {
            Button(resolvedTitle, action: perform)
                .buttonStyle(.trafficLight(highlight, role: resolvedRole, icon: resolvedIcon))
                .linkPointer()
                .onHover(perform: setHovered)
                .help(resolvedTitle)
                .accessibilityLabel(resolvedTitle)
                .disabled(!isAvailable)
                .popover(isPresented: $showsPopover, arrowEdge: .bottom) {
                    popoverContent
                }
                .onChange(of: isZoomed) { _, zoomed in
                    // A zoomed pane takes no split or arrange options, so the
                    // popover takes the moment off.
                    if zoomed { showsPopover = false }
                }
                .onDisappear {
                    isHovered = false
                    popoverTask?.cancel()
                }
                .preference(key: PanePopoverPresentedKey.self, value: showsPopover)
        }
    }

    // MARK: - Inherited zoom role

    /// True for a light in the zoom role, whatever its color: one with the standard
    /// `expand` action, or one in the `resize` role with a closure of its own.
    private var isZoomControl: Bool {
        if case .resize = role { return true }
        if case .preset(.expand) = behavior { return true }
        return false
    }

    /// The options the light's popover inherits with the zoom role. `nil` keeps the
    /// popover closed: in the minimized bar, while the pane is zoomed, or when the
    /// pane offers nothing to show.
    private var popoverOptions: PaneWindowOptions? {
        guard isZoomControl, placement == .header, !isZoomed else { return nil }
        guard let windowOptions, !windowOptions.isEmpty else { return nil }
        return windowOptions
    }

    @ViewBuilder
    private var popoverContent: some View {
        if let options = popoverOptions {
            PanePopover(
                splits: options.splits,
                slots: options.slots,
                arrangeOptions: options.arrangeOptions
            ) { performBehavior() }
        }
    }

    /// The zoom role's hover opens the popover after a small dwell, as on the standard
    /// green light, so sweeping the pointer across a header doesn't flash it.
    private func setHovered(_ hovering: Bool) {
        isHovered = hovering
        guard hovering, popoverOptions != nil else { return }
        schedulePopover(true, after: PaneControlTheme.flyoutDwell)
    }

    /// Opens or closes the popover, optionally after a delay; any new schedule replaces
    /// the one in flight.
    private func schedulePopover(_ open: Bool, after delay: Duration? = nil) {
        popoverTask?.cancel()
        popoverTask = Task {
            if let delay {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
            }
            guard isHovered else { return }
            withAnimation(PaneControlTheme.hoverAnimation) { showsPopover = open }
        }
    }

    /// False for a light the minimized bar leaves out. The bar keeps the lights that close
    /// or zoom the pane: those with that standard action, or, for a light with a closure
    /// of its own, those in the `close` or `resize` role.
    private var isShown: Bool {
        guard placement == .minimizedBar else { return true }
        switch behavior {
        case .preset(.close), .preset(.expand): return true
        case .preset(.minimize): return false
        case .custom:
            switch role {
            case .close, .resize: return true
            case .none, .accent, .minimize: return false
            }
        }
    }

    /// The role with the pane's zoom state folded in, so a `resize` light's arrows point
    /// the right way.
    private var resolvedRole: PaneControlButtonRole {
        if case .accent = role, case .preset(_) = behavior {
            return .accent
        }
        if case .resize = role { return .resize(isZoomed) }
        return role
    }

    private func perform() {
        if popoverOptions != nil {
            popoverTask?.cancel()
            // A zoom light over a pane that can't zoom only offers its options,
            // as the standard green light does.
            if case .preset(.expand) = behavior, !canZoom {
                withAnimation(PaneControlTheme.hoverAnimation) { showsPopover.toggle() }
                return
            }
            showsPopover = false
        }
        performBehavior()
    }

    private func performBehavior() {
        switch behavior {
        case .custom(let action): action()
        case .preset(let action): performPreset?(action)
        }
    }


    /// The glyph handed to the button style. `nil` leaves the style to the role's own glyph.
    ///
    /// - A custom `icon` always wins.
    /// - `none` and `accent` have no glyph of their own, so a light in one of those roles
    ///   borrows the glyph of its standard action, if it has one. Otherwise it shows nothing.
    private var resolvedIcon: Icon? {
        if let icon { return icon }
        guard role == .none || role == .accent, case .preset(let action) = behavior else {
            return nil
        }
        return switch action {
        case .close, .minimize: action.role.icon
        // Follows the pane's zoom state, like a `resize` light's arrows.
        case .expand: PaneControlButtonRole.resize(isZoomed).icon
        }
    }

    /// False while a standard action has no header to perform it, or the pane can't take it.
    private var isAvailable: Bool {
        guard case .preset(let action) = behavior else { return true }
        guard performPreset != nil else { return false }
        return switch action {
        case .close: true
        case .minimize: canMinimize
        // A light that can't zoom stays live while it has options to offer.
        case .expand: canZoom || popoverOptions != nil
        }
    }

    private var resolvedTitle: LocalizedStringKey {
        if let title { return title }
        return switch role {
        case .none, .accent: "Pane Control"
        case .close: "Close Pane"
        case .minimize: "Minimize Pane"
        case .resize: isZoomed ? "Shrink Pane" : "Expand Pane"
        }
    }
}

/// A pane's standard actions, which a ``PaneControl`` can take in place of a closure.
///
/// The pane's header performs them, with the same sounds as the standard lights.
public enum PaneControlAction: Sendable {
    /// Closes the pane.
    case close
    /// Moves the pane to the floating bar at the bottom of its tab.
    case minimize
    /// Zooms the pane to fill its tab, or restores the tiled layout while it's zoomed.
    case expand

    /// The role a light takes for this action when it's given none.
    public var role: PaneControlButtonRole {
        switch self {
        case .close: .close
        case .minimize: .minimize
        case .expand: .resize()
        }
    }
}

/// Where a pane's controls are shown.
public enum PaneControlPlacement: Sendable {
    /// At the trailing end of the pane's header.
    case header
    /// Beside the pane's restore button in the floating bar, while the pane is minimized.
    /// Only the lights that close or zoom the pane are shown there.
    case minimizedBar
}

/// Performs a pane's standard actions for the ``PaneControl``s in its header.
///
/// Two handlers are equal when they share an `id`, so SwiftUI can tell that the handler in
/// the environment hasn't changed and leave the controls that read it alone. A bare closure
/// can't be compared, and would invalidate them on every update of the header.
public struct PaneControlActionHandler: Equatable, Sendable {
    private let id: any Hashable & Sendable
    private let action: @MainActor (PaneControlAction) -> Void

    /// Creates a handler.
    ///
    /// - Parameters:
    ///   - id: What the handler acts on, such as the pane's ID. Handlers with the same `id`
    ///     must do the same thing, since SwiftUI treats them as one.
    ///   - action: Performs the standard action.
    public init(id: some Hashable & Sendable, action: @escaping @MainActor (PaneControlAction) -> Void) {
        self.id = id
        self.action = action
    }

    @MainActor
    public func callAsFunction(_ action: PaneControlAction) {
        self.action(action)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        AnyHashable(lhs.id) == AnyHashable(rhs.id)
    }
}

#Preview("Pane controls") {
    HStack(spacing: PaneControlTheme.spacing) {
        PaneControl(.minimize) {}
        PaneControl(.resize()) {}
        PaneControl(.accent,action: .expand)
        PaneControl(.close) {}
    }
    .panelControlGroup()
    .padding(40)
}
