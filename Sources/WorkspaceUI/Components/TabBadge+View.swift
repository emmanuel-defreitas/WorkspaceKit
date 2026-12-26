//
//  TabBadge+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SFSymbols
import SwiftUI

/// The badge at the leading end of a tab, drawn like Rex's: a small rounded card holding a
/// glyph, with one more card fanned out behind it for each further pane in the tab.
///
/// - The first icon is the front card. Give it the tab's focused pane.
/// - Cards behind the front one peek out to the trailing side and get a little shorter each,
///   so the badge reads as a deck. Only their edge shows.
/// - The deck fans out while the badge is active. A badge that is `fanned` keeps it out, for
///   one whose cards are things to count, such as pinned tabs.
/// - A tint colors the front card and turns its glyph white, as Rex does for a pane running
///   a program with a brand color. Without one the card is neutral and the glyph takes the
///   foreground style around the badge, so it dims with an unselected tab.
///
/// ```swift
/// TabBadgeView(icons: [.pane, .docs, .files])
/// TabBadgeView(icons: [.pane], tint: .orange)
/// ```
public struct TabBadgeView: View {

    @Environment(\.colorScheme) private var colorScheme

    /// One icon per card, front card first.
    private let icons: [Icon]
    /// The front card's color. `nil` draws the neutral card.
    private var tint: Color?
    /// Optional active badge in tab
    private var active: Bool
    /// Keeps the cards behind the front one showing while the badge isn't active.
    private var fanned = false

    /// Creates a stack of tab glyphs with explicit active and fan states.
    public init(icons: [Icon], tint: Color? = nil, active: Bool, fanned: Bool = false) {
        self.icons = icons
        self.tint = tint
        self.active = active
        self.fanned = fanned
    }

    /// Creates a tab badge with the standard presentation.
    public init (icons: [Icon], tint: Color? = nil) {
        self.icons = icons
        self.tint = tint
        self.active = false
    }

    public var body: some View {
        let shown = Array(icons.prefix(TabBadgeTheme.maxCards))
        let hasPeek = (active || fanned) && shown.count > 1

        ZStack(alignment: .leading) {
            ForEach(Array(shown.enumerated()), id: \.offset) { depth, icon in
                let offset: CGFloat = CGFloat(depth) * TabBadgeTheme.peek
                let rotation: CGFloat = depth == 0 ? TabBadgeTheme.rotationDegree : -(TabBadgeTheme.rotationDegree / 2) * offset
                TabBadgeCard(icon: icon, depth: depth, tint: depth == 0 ? tint : nil)
                    .offset(x:hasPeek ? offset : .zero)
                    .rotationEffect(.degrees(hasPeek ? rotation : .zero), anchor: .bottomLeading)
                    .zIndex(Double(-depth))
                    .shadow(color: .black.opacity(colorScheme == .dark ? 0.8 : 0.2), radius: CGFloat((depth + 1)) / 10, x: 1.5, y: 1)
            }
        }
        .frame(
            width: TabBadgeTheme.cardSize.width + CGFloat(max(shown.count - 1, 0)) * TabBadgeTheme.peek,
            height: TabBadgeTheme.cardSize.height,
            alignment: .leading
        )
        .opacity(active ? 1 : TabBadgeTheme.inactiveOpacity)
        // The tab's label already names it.
        .accessibilityHidden(true)
        .animation(.interactiveSpring, value: active)
    }
}

/// One card of the badge. `depth` counts back from the front card, which is 0.
private struct TabBadgeCard: View {
    let icon: Icon
    let depth: Int
    let tint: Color?

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let scale = TabBadgeTheme.scale(atDepth: depth)
        let shape = RoundedRectangle(cornerRadius: TabBadgeTheme.cornerRadius * scale, style: .continuous)

        IconView(icon: icon, variant: .solid, side: TabBadgeTheme.glyphSide)
            .foregroundStyle(tint == nil ? AnyShapeStyle(.foreground) : AnyShapeStyle(.white))
            // Cards behind the front one show only an edge, so their glyph is left out.
            .opacity(depth == 0 ? 1 : 0)
            .frame(width: TabBadgeTheme.cardSize.width, height: TabBadgeTheme.cardSize.height * scale)
            .background(TabBadgeTheme.fill(tint: tint, colorScheme), in: shape)
            .overlay { shape.strokeBorder(TabBadgeTheme.highlight(colorScheme), lineWidth: 0.5) }
            .overlay { shape.stroke(TabBadgeTheme.outline(colorScheme), lineWidth: 0.5) }

    }
}

#Preview {
    let pane = Icon.symbol(.rectangle)
    let docs = Icon.symbol(.textDocument)
    let files = Icon.symbol(.folder)

    VStack(alignment: .leading, spacing: 16) {
        TabBadgeView(icons: [pane])
        TabBadgeView(icons: [pane, docs, files], active: true)
        TabBadgeView(icons: [pane], tint: .orange)
        TabBadgeView(icons: [pane, docs], tint: .orange, active: true)
    }
    .padding(24)
}
