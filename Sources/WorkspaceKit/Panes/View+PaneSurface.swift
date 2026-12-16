//
//  View+PaneSurface.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI
import SwifterSwift

/// The surface of one pane: a rounded sheet of shaded material.
///
/// It's a material and not glass because glass darkens when its window leaves the front,
/// and nothing turns that off. A material can be held in its active look.
///
/// A pane without focus fades its content and takes a faint dark fill; the focused pane is
/// clear. Nothing outlines it: focus shows only through that fade. Panes in a window that isn't in front fade
/// a step further.
public struct PaneSurfaceView<Content: View>: View {
    /// Creates the workspace component from host inputs.
    public init(isFocused: Bool, namespace: Namespace.ID, @ViewBuilder content: () -> Content) { self.isFocused = isFocused; self.namespace = namespace; self.content = content() }

    public let isFocused: Bool
    public let namespace: Namespace.ID
    @ViewBuilder var content: Content

    @Environment(WorkspacePreferences.self) private var preferences
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive
    private let id = UUID()


    public var body: some View {
        let shape = PaneTheme.shape

        ZStack {

            shape.fill(isFocused ? AnyShapeStyle(.bar) : AnyShapeStyle(.quinary))
                .glassEffect(
                    isFocused ? .regular.interactive(false) : .identity.interactive(false),
                    in: shape
                )
                .glassEffectTransition(.matchedGeometry)
                .glassEffectUnion(id: id, namespace: namespace)
            content

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)

    }
}
