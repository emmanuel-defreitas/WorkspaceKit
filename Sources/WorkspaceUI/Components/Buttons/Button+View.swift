//
//  Button+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/28/26.
//

import ActionKit
import SFSymbols
import SwiftUI

/// A reusable button whose appearance is fully described by three axes:
///
/// - ``Style`` decides the layout (text with an optional leading icon, icon-only, toolbar, or
///   icon above its label).
/// - ``Variant`` decides the visual treatment (accent, filled, outline, ghost, link).
/// - ``Size`` decides the metrics (font, control height, padding, corner radius).
///
/// Its icon is an ``Icon``, drawn as an SF Symbol (``IconView``):
///
/// ```swift
/// ButtonView("Save", variant: .accent) { save() }
/// ButtonView("New Tab", icon: .newTab) { newTab() }
/// ButtonView(icon: .symbol(.sidebarLeft), label: "Toggle Sidebar", style: .toolbar) { toggle() }
/// ```
///
/// - The icon follows the symbol variant around it, so `symbolVariant(.fill)` on the button
///   draws the solid icon.
/// - Each press plays the icon's motion, and the button's sound: a tap unless another cue,
///   or none, is given.
/// - A tint colors the content of an outline or ghost button, in place of the primary color.
/// - An icon variant fixes how the icon is drawn, whatever the symbol variant around it.
public struct ButtonView: View {

    let action: () -> Void
    let label: String?
    let icon: Icon?
    let iconVariant: IconVariant?
    let style: Style
    let variant: Variant
    let size: Size
    let tint: Color?
    let sound: ActionSound?

    /// How many times the button has been pressed. Each change plays the icon's motion.
    @State private var presses = 0

    /// Creates a text button with an optional leading icon.
    public init(
        _ label: String,
        icon: Icon? = nil,
        iconVariant: IconVariant? = nil,
        style: Style = .default,
        variant: Variant = .filled,
        size: Size = .medium,
        tint: Color? = nil,
        sound: ActionSound? = .tap,
        action: @escaping () -> Void
    ) {
        self.label = label
        self.icon = icon
        self.iconVariant = iconVariant
        self.style = style
        self.variant = variant
        self.size = size
        self.tint = tint
        self.sound = sound
        self.action = action
    }

    /// Creates an icon-only button.
    ///
    /// The `label` is not drawn; it becomes the accessibility label and the tooltip. With
    /// the `vertical` style it is drawn under the icon.
    public init(
        icon: Icon,
        label: String? = nil,
        iconVariant: IconVariant? = nil,
        style: Style = .iconOnly,
        variant: Variant = .ghost,
        size: Size = .medium,
        tint: Color? = nil,
        sound: ActionSound? = .tap,
        action: @escaping () -> Void
    ) {
        self.label = label
        self.icon = icon
        self.iconVariant = iconVariant
        self.style = style
        self.variant = variant
        self.size = size
        self.tint = tint
        self.sound = sound
        self.action = action
    }

    public var body: some View {
        if let hiddenLabel {
            button
                .accessibilityLabel(hiddenLabel)
                .help(hiddenLabel)
                .focusable(false, interactions: [])
        } else {
            button
        }
    }

    private var button: some View {
        Button {
            presses += 1
            sound?.play()
            action()
        } label: {
            content
        }
        .buttonStyle(ButtonViewStyle(style: style, variant: variant, size: size, tint: tint))
        .linkPointer()
        .buttonBorderShape(style == .toolbar ? .circle : .automatic)
    }

    /// Lays out the label content according to `style`.
    @ViewBuilder
    private var content: some View {
        switch style {
        case .default:
            HStack(spacing: size.iconSpacing) {
                glyph
                if let label {
                    Text(label)
                        .lineLimit(1)
                }
            }
        case .vertical:
            VStack(spacing: size.verticalSpacing) {
                glyph
                if let label {
                    Text(label)
                        .font(.caption2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
        case .iconOnly, .toolbar:
            if icon != nil {
                glyph
            } else if let label {
                // Fall back to the first character so an icon-only button is never empty.
                Text(String(label.prefix(1)))
            }
        }
    }

    /// The icon, when there is one, at the size's side.
    @ViewBuilder
    private var glyph: some View {
        if let icon {
            IconView(icon: icon, variant: iconVariant, side: size.iconSide, playWhen: presses)
                .fontWeight(.bold)
        }
    }

    /// The label to expose to accessibility and tooltips when it is not drawn on screen.
    private var hiddenLabel: String? {
        guard style == .iconOnly || style == .toolbar, icon != nil else { return nil }
        return label
    }
}

// MARK: - Preview

#Preview("Variants × Sizes") {
    Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 16) {
        ForEach(ButtonView.Variant.allCases, id: \.self) { variant in
            GridRow {
                ForEach(ButtonView.Size.allCases, id: \.self) { size in
                    ButtonView("Continue", icon: .symbol(.arrowRight), variant: variant, size: size) {}
                }
                ButtonView("Disabled", variant: variant) {}
                    .disabled(true)
            }
        }
    }
    .padding()
}

#Preview("Icon styles") {
    Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 16) {
        ForEach(ButtonView.Variant.allCases, id: \.self) { variant in
            GridRow {
                ForEach(ButtonView.Size.allCases, id: \.self) { size in
                    ButtonView(icon: .symbol(.house), label: "Home", variant: variant, size: size) {}
                }
                ForEach(ButtonView.Size.allCases, id: \.self) { size in
                    ButtonView(icon: .symbol(.sidebarLeft), label: "Toggle Sidebar", style: .toolbar, variant: variant, size: size) {}
                }
                ButtonView(icon: .symbol(.personCropCircle), label: "Account", style: .vertical, variant: variant) {}
                    .symbolVariant(.fill)
            }
        }
    }
    .padding()
}
