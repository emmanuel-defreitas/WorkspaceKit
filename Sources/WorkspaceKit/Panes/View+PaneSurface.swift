//
//  View+PaneSurface.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI

/// A rounded glass surface that clips the hosted document to its assigned pane.
///
/// Use a shared namespace for sibling surfaces. Focus determines
/// the glass style over the document background. Overlay the header outside the content clip.
public struct PaneSurfaceView<Content: View>: View {
    /// Wraps a document in a focus-aware surface using the shared glass namespace.
    public init(
        isFocused: Bool,
        contentOpacity: Double = 1,
        namespace: Namespace.ID,
        @ViewBuilder content: () -> Content
    ) {
        self.isFocused = isFocused
        self.contentOpacity = contentOpacity
        self.namespace = namespace
        self.content = content()
    }

    /// Whether the surface belongs to the focused pane.
    public let isFocused: Bool
    /// Dims only the document, never the surface, so a pane without focus fades without
    /// becoming see-through.
    public let contentOpacity: Double
    /// The namespace shared by glass surfaces in one layout.
    public let namespace: Namespace.ID
    @ViewBuilder var content: Content

    private let id = UUID()

    public var body: some View {
        let shape = PaneTheme.shape

        ZStack {
            shape.fill(Color(nsColor: .textBackgroundColor))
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
                .opacity(contentOpacity)
                .clipShape(shape)

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)

    }
}
