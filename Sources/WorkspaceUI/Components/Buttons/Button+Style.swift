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

/// Applies a ``PanelControlButtonStyle``'s style, variant and size to a SwiftUI `Button`.
public struct PanelControlButtonStyle<S: InsettableShape, F: ShapeStyle>: ButtonStyle {
    private  let role: PaneControlButtonRole
    private let shape: S
    private let fill: F?
    private let iconOverride: Icon?

    @Environment(\.isPanelControlGroupHovered) private var isGroupHovered
    @Environment(\.controlActiveState) private var controlActiveState
    @Environment(\.isEnabled) private var isEnabled
    @State private var isIndividuallyHovered = false

    public init(
        role: PaneControlButtonRole = .none,
        in shape: S = Circle(),
        fill: F? = nil,
        icon: Icon? = nil
    ) {
        self.role = role
        self.shape = shape
        self.fill = fill
        self.iconOverride = icon
    }

    private var showIcon: Bool {
        isEnabled && (isGroupHovered || isIndividuallyHovered)
    }

    private var isWindowActive: Bool {
        controlActiveState == .key || isGroupHovered || isIndividuallyHovered
    }

    public func makeBody(configuration: Configuration) -> some View {
        ZStack {
                // Base fill (custom ShapeStyle if provided, otherwise role color)
            if let fill, isWindowActive && isEnabled {
                shape.fill(fill)
            } else {
                shape.fill(activeBackgroundColor)
            }

                // Subtle inner border matching native macOS controls
            shape
                .strokeBorder(Color.black.opacity(0.18), lineWidth: 0.5)

                // Hover glyph
            if let symbolName = iconOverride?.name {
                Image(systemName: symbolName)
                    .font(.system(size: 7.5, weight: .heavy))
                    .foregroundStyle(Color.black.opacity(0.65))
                    .opacity(showIcon ? 1 : 0)
            }
        }
        .frame(width: 12, height: 12)
        .brightness(configuration.isPressed ? -0.15 : 0)
        .contentShape(shape)
        .onHover { isIndividuallyHovered = $0 }
    }

    private var activeBackgroundColor: Color {
        guard isEnabled else {
            return Color(nsColor: .systemGray).opacity(0.25)
        }
        return isWindowActive ? role.defaultColor : Color(nsColor: .systemGray).opacity(0.35)
    }
}

