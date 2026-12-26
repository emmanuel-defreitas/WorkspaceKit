//
//  Icon+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// An ``Icon`` drawn by the system in a square of a given side.
///
/// ```swift
/// IconView(icon: .pane)
/// IconView(icon: .pane)
///     .symbolVariant(.fill)
/// IconView(icon: .sidebar, variant: .duotone, side: IconTheme.toolbarSide)
/// ```
///
/// - With no variant given, it draws the filled symbol wherever the symbol variant is
///   `.fill`, and the outline everywhere else. A variant given at creation always wins.
/// - It takes the foreground style around it, hierarchical ones such as `.secondary`
///   included.
/// - It bounces each time `playWhen` changes. It doesn't play on its own, so a button's
///   clicks are never taken by its icon.
/// - `isBold` draws the symbol at a heavier weight.
/// - It says nothing to VoiceOver: name the control it sits in.
public struct IconView: View {
    /// The symbol rendered by this view.
    public let icon: Icon
    /// The variant to draw. `nil` follows the symbol variant around the view.
    public var variant: IconVariant?
    /// The icon's width and height.
    public var side: CGFloat = IconTheme.side
    /// Draws the icon with a heavier line.
    public var isBold = false
    /// A value whose changes play the icon's bounce, such as a count of presses.
    public var playWhen: AnyHashable?

    @Environment(\.symbolVariants) private var symbolVariants

    /// Configures a glyph’s variant, dimensions, weight and animation trigger.
    ///
    /// - Parameters:
    ///   - icon: The icon to draw.
    ///   - variant: The variant to draw. `nil` follows the symbol variant around the view.
    ///   - side: The icon's width and height.
    ///   - isBold: Draws the icon with a heavier line.
    ///   - playWhen: A value whose changes play the icon's bounce.
    public init(
        icon: Icon,
        variant: IconVariant? = nil,
        side: CGFloat = IconTheme.side,
        isBold: Bool = false,
        playWhen: AnyHashable? = nil
    ) {
        self.icon = icon
        self.variant = variant
        self.side = side
        self.isBold = isBold
        self.playWhen = playWhen
    }

    public var body: some View {
        Image(systemName: icon.name)
            .resizable()
            .scaledToFit()
            .fontWeight(isBold ? .bold : .regular)
            .symbolRenderingMode(isLayered ? .hierarchical : .monochrome)
            .symbolEffect(.bounce, value: playWhen)
            .environment(\.symbolVariants, isFilled ? .fill : .none)
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }

    /// The variant asked for, or the one the symbol variant stands for.
    private var resolvedVariant: IconVariant {
        variant ?? (symbolVariants.contains(.fill) ? .solid : .outline)
    }

    private var isFilled: Bool { resolvedVariant == .solid || resolvedVariant == .tonal }
    private var isLayered: Bool { resolvedVariant == .duotone || resolvedVariant == .tonal }
}

// MARK: - Preview

#Preview {
    let symbols: [Icon] = [.symbol(.folder), .symbol(.gearshape), .symbol(.plus), .symbol(.bell)]

    Grid(horizontalSpacing: 16, verticalSpacing: 16) {
        GridRow {
            ForEach(IconVariant.allCases, id: \.self) { variant in
                IconView(icon: .symbol(.folder), variant: variant, side: 32)
            }
        }
        GridRow {
            ForEach(symbols, id: \.self) { IconView(icon: $0, side: 32) }
        }
        GridRow {
            ForEach(symbols, id: \.self) { IconView(icon: $0, side: 32) }
        }
        .symbolVariant(.fill)
    }
    .padding()
}
