//
//  View+PaneIcon.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// A pane's icon, drawn solid in a square of a given side. It takes the foreground style
/// around it, and says nothing to VoiceOver: the pane's title is always beside it.
public struct PaneIconView: View {
    @Environment(\.workspaceIcons) private var icons

    /// Draws a workspace symbol at the requested size in points.
    public init(icon: Icon, side: CGFloat = PaneTheme.iconSide) { self.icon = icon; self.side = side }

    /// The saved or fallback symbol to display.
    public let icon: Icon
    /// The icon's width and height.
    public var side: CGFloat = PaneTheme.iconSide

    public var body: some View {
        IconView(icon: icons.resolve(icon), variant: .solid, side: side)
    }
}

public extension Label where Title == Text, Icon == PaneIconView {

    /// A pane's title beside its icon, for chips and miniatures.
    init(pane: Pane) {
        self.init {
            Text(pane.title)
        } icon: {
            PaneIconView(icon: pane.displayIcon)
        }
    }
}
