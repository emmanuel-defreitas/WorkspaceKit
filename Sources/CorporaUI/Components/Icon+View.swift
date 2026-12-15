//
//  Icon+View.swift
//  CorporaUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Jiggicons
import SwiftUI

/// An ``Icon`` drawn in a square of a given side: by Jiggicons, or by the system when it is
/// an SF Symbol.
///
/// ```swift
/// IconView(icon: .pane)
/// IconView(icon: .pane)
///     .symbolVariant(.fill)
/// IconView(icon: .sidebar, variant: .duotone, side: IconTheme.toolbarSide)
/// ```
///
/// - With no variant given, it draws the solid icon wherever the symbol variant is `.fill`,
///   and the outline everywhere else. A variant given at creation always wins.
/// - It takes the foreground style around it, hierarchical ones such as `.secondary`
///   included. Glass is the exception: it keeps its own colors.
/// - It plays the icon's motion each time `playWhen` changes, and stays still under Reduce
///   Motion. It doesn't play on its own, so a button's clicks are never taken by its icon.
/// - `isBold` thickens the line. Glass icons ignore it.
/// - Tonal is the solid icon with one shape dimmed (``IconVariant/tonal``).
/// - It says nothing to VoiceOver: name the control it sits in.
/// - Menus only show system symbols, so a menu item takes ``Icon/symbolName`` instead.
/// - An SF Symbol is drawn filled for every variant but outline and duotone, and bounces
///   where a Jiggicon plays its motion.
public struct IconView: View {
    public let icon: Icon
    /// The variant to draw. `nil` follows the symbol variant around the view.
    public var variant: IconVariant?
    /// The icon's width and height.
    public var side: CGFloat = IconTheme.side
    /// Draws the icon with a heavier line.
    public var isBold = false
    /// A value whose changes play the icon's motion, such as a count of presses.
    public var playWhen: AnyHashable?

    @Environment(\.symbolVariants) private var symbolVariants
    @Environment(\.symbolRenderingMode) private var symbolRenderingMode
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// When the motion being played began. `nil` while the icon rests.
    @State private var start: Date?

    /// - Parameters:
    ///   - icon: The icon to draw.
    ///   - variant: The variant to draw. `nil` follows the symbol variant around the view.
    ///   - side: The icon's width and height.
    ///   - isBold: Draws the icon with a heavier line.
    ///   - playWhen: A value whose changes play the icon's motion.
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
        drawing
            .frame(width: side, height: side)
            .accessibilityHidden(true)
            .onChange(of: playWhen) { play() }
    }

    @ViewBuilder
    private var drawing: some View {
        if icon.kind == .symbol {
            symbol
        } else if let data = icon.data(for: resolvedVariant) {
            if resolvedVariant == .glass {
                // Glass has colors of its own, so it is drawn as it is.
                frames(of: data, color: nil)
            } else {
                // Jiggicons paints on a canvas, which draws nothing under a style such as
                // `.secondary`. So the foreground style is laid down as a shape, and the
                // icon, drawn opaque, cuts it out.
                Rectangle()
                    .fill(.foreground)
                    .mask { mask(of: data) }
            }
        } else {
            // An icon whose drawing isn't in the app yet still takes its space.
            Color.clear
        }
    }

    /// The icon as an SF Symbol, which the system draws in the foreground style around it.
    private var symbol: some View {
        Image(systemName: icon.name)
            .resizable()
            .scaledToFit()
            .fontWeight(isBold ? .bold : .regular)
            .symbolRenderingMode(resolvedVariant == .duotone || resolvedVariant == .tonal ? .hierarchical : .monochrome)
            .symbolRenderingMode(symbolRenderingMode)
            .symbolEffect(.bounce, value: playWhen)
            .environment(\.symbolVariants, resolvedVariant == .outline || resolvedVariant == .duotone ? .none : .fill)
    }

    /// The opaque icon the foreground style is cut to. A bold one is the icon drawn again a
    /// little to each side of itself, which thickens every line.
    @ViewBuilder
    private func mask(of data: JiggiconData) -> some View {
        if isBold {
            let spread = side * IconTheme.boldSpread
            ZStack {
                ForEach([CGSize(width: spread, height: 0), CGSize(width: -spread, height: 0),
                         CGSize(width: 0, height: spread), CGSize(width: 0, height: -spread)], id: \.debugDescription) {
                    frames(of: data, color: .black).offset($0)
                }
            }
        } else {
            frames(of: data, color: .black)
        }
    }

    /// The icon at rest, or the frames of its motion while it plays.
    @ViewBuilder
    private func frames(of data: JiggiconData, color: Color?) -> some View {
        if let start {
            TimelineView(.animation) { timeline in
                JiggiconFrame(
                    icon: data,
                    variant: drawnVariant,
                    color: color,
                    seconds: timeline.date.timeIntervalSince(start)
                )
            }
        } else {
            JiggiconFrame(icon: data, variant: drawnVariant, color: color)
        }
    }

    /// The variant asked for, or the one the symbol variant stands for.
    private var resolvedVariant: IconVariant {
        variant ?? (symbolVariants.contains(.fill) ? .solid : .outline)
    }

    /// The same variant as Jiggicons names it.
    private var drawnVariant: JiggiconVariant { resolvedVariant.jiggicon }

    // MARK: - Motion

    private func play() {
        guard !reduceMotion, let data = icon.data(for: resolvedVariant), data.ms > 0 else { return }
        let started = Date()
        start = started
        Task {
            try? await Task.sleep(for: .milliseconds(data.ms + 50))
            // A later play owns the clock by now; leave it running.
            if start == started { start = nil }
        }
    }
}

// MARK: - Preview

#Preview {
    let jiggicons: [Icon] = [.jiggicon("folder"), .jiggicon("settings"), .jiggicon("add"), .jiggicon("bell")]
    let symbols: [Icon] = [.symbol(.folder), .symbol(.gearshape), .symbol(.plus), .symbol(.bell)]

    Grid(horizontalSpacing: 16, verticalSpacing: 16) {
        GridRow {
            ForEach(IconVariant.allCases, id: \.self) { variant in
                IconView(icon: .jiggicon("folder"), variant: variant, side: 32)
            }
        }
        GridRow {
            ForEach(jiggicons, id: \.self) { IconView(icon: $0, side: 32) }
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
