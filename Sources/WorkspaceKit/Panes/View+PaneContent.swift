//
//  View+PaneContent.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI
import WorkspaceCore

/// What a pane shows: the host's content, or the pane's icon and name placeholder.
public struct PaneContentView: View {
    /// Resolves the supplied pane using the nearest content store or kind registry.
    public init(pane: Pane) { self.pane = pane }

    /// The pane descriptor passed to the selected renderer.
    public let pane: Pane

    @Environment(\.paneContentStore) private var content: PaneContentStore?
    /// The kind registry, when the host installed one.
    @Environment(\.paneKindRegistry) private var registry: PaneKindRegistry?
    /// Acts on the pane when the view lives inside a workspace.
    @Environment(WorkspaceController.self) private var controller: WorkspaceController?

    public var body: some View {
        if let content {
            content.view(for: pane)
        } else if let registry, let controller {
            let kind = controller.kind(of: pane.id)
            if let view = registry.view(for: kind, pane: pane, controller: controller, workspaceID: nil) {
                view
            } else {
                placeholder
            }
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
