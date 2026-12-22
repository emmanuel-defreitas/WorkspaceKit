//
//  View+PaneSurface.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI
import SwifterSwift

/// A rounded glass surface that clips the hosted document to its assigned pane.
///
/// Use a shared namespace for sibling surfaces. Focus and sidebar visibility
/// determine the background material. Overlay the header outside the content clip.
public struct PaneSurfaceView<Content: View>: View {
    /// Wraps a document in a focus-aware surface using the shared glass namespace.
    public init(isFocused: Bool, namespace: Namespace.ID, @ViewBuilder content: () -> Content) { self.isFocused = isFocused; self.namespace = namespace; self.content = content() }

    /// Whether the surface belongs to the focused pane.
    public let isFocused: Bool
    /// The namespace shared by glass surfaces in one layout.
    public let namespace: Namespace.ID
    @ViewBuilder var content: Content

    @Environment(WorkspacePreferences.self) private var preferences
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive
    private let id = UUID()


    /// What an unfocused pane is made of: thin material when the sidebar is closed and
    /// the pane touches the window edge, otherwise the standard shaded bar.
    private var surfaceStyle: AnyShapeStyle {
        if isFocused { return AnyShapeStyle(.bar.opacity(1)) }
        if !preferences.isSidebarVisible { return AnyShapeStyle(.thinMaterial) }
        return AnyShapeStyle(.bar.opacity(colorScheme == .dark ? 1 : 0.5))
    }

    public var body: some View {
        let shape = PaneTheme.shape

        ZStack {

            shape.fill(surfaceStyle)
                .glassEffect(
                    isFocused ? .clear.interactive(false) : .regular.interactive(false),
                    in: shape
                )
                .glassEffectTransition(.matchedGeometry)
                .glassEffectUnion(id: id, namespace: namespace)

            // A document's minimum size must not push the header or glass into a
            // neighboring pane. Keep the header outside the document's clip.
            content
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .clipShape(shape)

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)

    }
}
