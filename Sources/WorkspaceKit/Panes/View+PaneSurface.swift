//
//  View+PaneSurface.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI
import SwifterSwift
import Specular

/// The surface of one pane: a rounded sheet of shaded material.
///
/// It's a material and not glass because glass darkens when its window leaves the front,
/// and nothing turns that off. A material can be held in its active look.
/// Its edge is a Specular rim, lit from the pointer, and a faint shadow lifts it off the well.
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


    private func paneSpecularColor(for colorScheme: ColorScheme) -> SpecularSurface {
        if colorScheme == .dark {
            return .init(lit: .init(.white, opacity: 0.03, x: -2, y: 2, blur: 2), dim: .init(.black, opacity: 0.2, x: 2, y: -2, blur: 2))
        }
        return .init(lit: .init(.white, opacity: 1, x: -3, y: 2, blur: 1), dim: .init(.black, opacity: 0.1, x: 3, y: -1, blur: 1))

    }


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
