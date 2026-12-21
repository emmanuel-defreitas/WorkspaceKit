//
//  Button+Style.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// Applies a ``ButtonView``'s style, variant and size to a SwiftUI `Button`.
struct ButtonViewStyle: ButtonStyle {
    let style: ButtonView.Style
    let variant: ButtonView.Variant
    let size: ButtonView.Size
    /// The color of an outline or ghost button's content. `nil` is the primary color.
    var tint: Color?

    func makeBody(configuration: Configuration) -> some View {
        ButtonViewBody(configuration: configuration, style: style, variant: variant, size: size, tint: tint)
    }
}

/// Resolves the concrete colours and metrics for one render of the button.
///
/// Split out of ``ButtonViewStyle`` so it can own hover state via `@State`.
private struct ButtonViewBody: View {
    let configuration: ButtonStyle.Configuration
    let style: ButtonView.Style
    let variant: ButtonView.Variant
    let size: ButtonView.Size
    let tint: Color?

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovering = false

    var body: some View {
        let shape = ButtonView.borderShape(style: style, size: size)

        configuration.label
            .font(size.font)
            .fontWeight(.medium)
            .foregroundStyle(foreground)
            .underline(variant == .link && isHovering)
            .padding(.horizontal, horizontalPadding)
            .frame(width: fixedWidth, height: style == .vertical ? size.verticalSide : size.controlHeight)
            .background(background, in: shape)
            .overlay {
                if variant == .outline {
                    // `AnyShape` is not insettable, so inset by half the line width to keep
                    // the stroke inside the edge.
                    shape.stroke(.primary.opacity(0.25), lineWidth: 1).padding(0.5)
                }
            }
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.12), value: isHovering)
            .onHover { isHovering = $0 }
            .glassEffect(glass, in: glassShape)
    }

    // MARK: - Layout

    /// Icon-only and vertical styles are square; text styles size to their content.
    private var fixedWidth: CGFloat? {
        switch style {
        case .toolbar, .iconOnly: size.controlHeight
        case .vertical: size.verticalSide
        case .default: nil
        }
    }

    /// The outline of the button's glass. Glass is a capsule unless told otherwise, which on
    /// the square of a `vertical` button is a circle, so that style hands over its own shape.
    private var glassShape: AnyShape {
        style == .vertical ? ButtonView.borderShape(style: style, size: size) : AnyShape(.capsule)
    }

    private var horizontalPadding: CGFloat {
        style == .default && variant != .link ? size.horizontalPadding : 0
    }

    // MARK: - Colours

    private var glass: Glass {
        switch variant {
        case .accent: .clear.tint(.accentColor).interactive()
        case .filled: .clear.tint(.primary.opacity(0.8)).interactive()
        case .outline: .regular.tint(.clear).interactive()
        case .link, .ghost: .identity
        }
    }

    private var foreground: AnyShapeStyle {
        switch variant {
        case .accent: AnyShapeStyle(.white)
        case .link: AnyShapeStyle(Color.accentColor)
        case .filled: AnyShapeStyle(.windowBackground)
        case .outline, .ghost: tint.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.primary)
        }
    }

    private var background: AnyShapeStyle {
        switch variant {
        case .accent:
            return AnyShapeStyle(Color.accentColor.opacity(interactionOpacity(idle: 1, hover: 0.9, pressed: 0.8)))
        case .filled:
            return AnyShapeStyle(Color.primary.opacity(interactionOpacity(idle: 0.09, hover: 0.13, pressed: 0.18)))
        case .outline:
            return AnyShapeStyle(Color.primary.opacity(interactionOpacity(idle: 0, hover: 0.06, pressed: 0.12)))
        case .ghost:
            if style == .toolbar { return AnyShapeStyle(.clear) }
            return AnyShapeStyle(Color.primary.opacity(interactionOpacity(idle: 0, hover: 0.06, pressed: 0.12)))
        case .link:
            return AnyShapeStyle(.clear)
        }
    }

    /// Picks an opacity for the current interaction state. Pressed wins over hover.
    private func interactionOpacity(idle: Double, hover: Double, pressed: Double) -> Double {
        if configuration.isPressed { return pressed }
        if isHovering { return hover }
        return idle
    }
}

/// Draws a `Button` as one window-style light, the size of the window's own traffic lights.
///
/// The button's label isn't drawn: the light's role picks its color and its glyph. Name the
/// button with `accessibilityLabel` and `help`. Apply it as `.buttonStyle(.trafficLight(...))`.
///
/// - With ``PaneControlHighlight/always`` the light wears its color whenever the window is
///   in front, and shows its glyph on hover, as the window's controls do.
/// - With ``PaneControlHighlight/onHover`` it's a gray dot at rest, and takes its color and
///   glyph together on hover.
/// - Hover over a group of lights wrapped in ``View/panelControlGroup()`` lights them all.
public struct PanelControlButtonStyle<ControlShape: InsettableShape>: ButtonStyle {
    let highlight: PaneControlHighlight
    let role: PaneControlButtonRole
    let shape: ControlShape
    /// Stands in for the role's color while lit. `nil` takes the role's color.
    let fill: Color?
    /// Reverses the `resize` role's arrows.
    let isExpanded: Bool
    /// Stands in for the role's glyph. `nil` takes the role's glyph.
    let icon: Icon?

    /// Creates the style. The convenience initializers in `ButtonStyle+PanelControl.swift`
    /// fill in the circle and the fill.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        fill: Color?,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) {
        self.highlight = highlight
        self.role = role
        self.shape = shape
        self.fill = fill
        self.isExpanded = isExpanded
        self.icon = icon
    }

    public func makeBody(configuration: Configuration) -> some View {
        PanelControlBody(configuration: configuration, style: self)
            .focusable(false)
    }
}

/// Resolves one light's color and glyph for the current render.
///
/// Split out of ``PanelControlButtonStyle`` so it can own hover state via `@State`.
private struct PanelControlBody<ControlShape: InsettableShape>: View {
    let configuration: ButtonStyle.Configuration
    let style: PanelControlButtonStyle<ControlShape>

    @Environment(\.isPanelControlGroupHovered) private var isGroupHovered
    @Environment(\.appearsActive) private var appearsActive
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @State private var isHovered = false

    var body: some View {
        ZStack {
            style.shape.fill(foreground)
            // The hairline inside the edge, as on the window's controls.
            style.shape
                .strokeBorder(PaneControlTheme.strokeColor, lineWidth: 0.5)

            if let glyph {
                Image(systemName: glyph.name)
                    .font(.system(size: PaneControlTheme.glyphSize, weight: .black))
                    .foregroundStyle(foreground.mix(with: .black, by: colorScheme == .dark ? 0.8 : 0.3))
                    .opacity(showsGlyph ? 1 : 0)
            }
        }
        .frame(width: PaneControlTheme.side, height: PaneControlTheme.side)
        .glassEffect(.clear.interactive())
        // A little room around the light, so it's easy to hit.
        .padding(PaneControlTheme.hitInset)
        .contentShape(.rect)
        .animation(PaneControlTheme.hoverAnimation, value: isLit)
        .animation(PaneControlTheme.hoverAnimation, value: showsGlyph)
        .onHover { isHovered = $0 }
    }

    /// True while the pointer is on this light or on its group.
    private var isPointerOn: Bool { isGroupHovered || isHovered }

    /// True while the light wears its color instead of the resting gray.
    private var isLit: Bool {
        guard isEnabled else { return false }
        switch style.highlight {
        case .always: return appearsActive || isPointerOn
        case .onHover: return isPointerOn
        }
    }

    private var showsGlyph: Bool { isEnabled && isPointerOn }

    private var glyph: Icon? { style.icon ?? style.role.icon(isExpanded: style.isExpanded) }

    private var foreground: Color {
        guard isEnabled else { return Color(.systemGray) }
        guard isLit else { return PaneControlTheme.restingColor }
        return style.fill ?? style.role.color.opacity(0.7)
    }

    private var background: Color {
        guard isEnabled else { return Color(.systemGray) }
        guard isLit else { return PaneControlTheme.restingColor }
        return Color(.windowBackgroundColor)
    }

    private var fill: Color {
        guard isEnabled else { return Color(.systemGray) }
        guard isLit else { return PaneControlTheme.restingColor }
        return style.fill ?? style.role.color
    }
}

