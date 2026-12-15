//
//  View+PaneContent.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI

/// What a pane shows. A placeholder for now: the pane's icon and name.
// TODO: - Render the pane's real content here once panes carry a content type.
public struct PaneContentView: View {
    /// Creates the workspace component from host inputs.
    public init(pane: Pane) { self.pane = pane }

    public let pane: Pane

    @Environment(WorkspacePaneContent.self) private var content: WorkspacePaneContent?

    public var body: some View {
        if let content {
            content.view(for: pane)
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        VStack(spacing: 8) {
            PaneIconView(icon: pane.displayIcon, side: PaneTheme.placeholderIconSide)
                .foregroundStyle(.tertiary)
            Text(pane.title)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}
