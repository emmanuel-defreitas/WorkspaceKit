//
//  Store+PaneKindRegistry.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import Observation
import SwiftUI
import WorkspaceUI

/// The host's named pane kinds, shared by live panes and sidebar previews.
///
/// Register each kind once, then open panes with ``WorkspaceController/openPane(of:title:icon:toward:)``
/// or let tabs default to the untitled placeholder. The registry is an `@Observable`
/// reference: the host owns its lifetime alongside the controller.
@MainActor
@Observable
public final class PaneKindRegistry {

    /// The registered kinds, with the default kind first.
    public private(set) var kinds: [PaneKind]

    /// Kinds each workspace allows. A workspace left out allows every registered kind.
    var allowedByWorkspace: [Workspace.ID: Set<PaneKind>]

    private var renderers: [PaneKind: @MainActor (PaneContext) -> AnyView]

    /// Starts a registry with the untitled kind and its empty renderer.
    public init() {
        kinds = [PaneKind()]
        allowedByWorkspace = [:]
        renderers = [PaneKind(): { _ in AnyView(EmptyView()) }]
    }

    // MARK: - Registration

    /// Registers a renderer for a kind, keeping registration order (default first).
    public func register<Content: View>(
        _ kind: PaneKind,
        constrain workspaceID: Workspace.ID? = nil,
        @ViewBuilder renderer: @escaping (PaneContext) -> Content
    ) {
        if kinds.first(where: { $0 == kind }) == nil {
            kinds.append(kind)
        }
        if let workspaceID {
            allowedByWorkspace[workspaceID, default: []].insert(kind)
        }
        renderers[kind] = { context in
            AnyView(renderer(context))
        }
    }

    // MARK: - Reading

    /// The `view` a registered kind produces, or `nil` for an unregistered kind.
    @MainActor public func view(for kind: PaneKind, pane: Pane, controller: WorkspaceController, workspaceID: Workspace.ID?) -> AnyView? {
        let context = PaneContext(pane: pane, controller: controller, workspaceID: workspaceID)
        return renderer(for: kind)?(context)
    }

    /// The renderer for a kind, or `nil` for an unregistered kind.
    func renderer(for kind: PaneKind) -> (@MainActor (PaneContext) -> AnyView)? { renderers[kind] }

    /// Removes a kind's registration and its workspace constraints.
    /// Existing panes that saved the kind fall back to their workspace's default.
    @discardableResult
    public func unregister(_ kind: PaneKind) -> Bool {
        guard let index = kinds.firstIndex(of: kind) else { return false }
        kinds.remove(at: index)
        renderers[kind] = nil
        for (workspaceID, allowed) in allowedByWorkspace {
            var allowed = allowed
            allowed.remove(kind)
            if allowed.isEmpty {
                allowedByWorkspace[workspaceID] = nil
            } else {
                allowedByWorkspace[workspaceID] = allowed
            }
        }
        return true
    }
}

public extension EnvironmentValues {
    /// The host's pane kind registry, if one is installed.
    @Entry var paneKindRegistry: PaneKindRegistry? = nil
}
