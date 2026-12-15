//
//  Store+PaneContent.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import SwiftUI
import WorkspaceCore

/// Host content shared by live panes and sidebar previews. The host owns its model lifetime.
@Observable
public final class WorkspacePaneContent {
    private let render: (Pane) -> AnyView

    /// Supplies application content for each stable pane identity.
    public init<Content: View>(@ViewBuilder content: @escaping (Pane) -> Content) {
        render = { AnyView(content($0)) }
    }

    func view(for pane: Pane) -> AnyView { render(pane) }
}
