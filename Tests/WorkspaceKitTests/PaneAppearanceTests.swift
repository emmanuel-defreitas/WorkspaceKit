//
//  PaneAppearanceTests.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import AppKit
import SwiftUI
import Testing
import WorkspaceCore
import WorkspaceKit

/// Checks the document background and focus-dependent glass in both window states.
@MainActor
@Suite(.serialized)
struct PaneAppearanceTests {
    @Test func surfaceMatchesDocumentBackgroundAndGlass() throws {
        for scheme in [ColorScheme.light, .dark] {
            for focused in [true, false] {
                for active in [true, false] {
                    let actual = try render(SurfaceFixture(focused: focused, reference: false), scheme, active)
                    let baseline = try render(SurfaceFixture(focused: focused, reference: true), scheme, active)
                    #expect(actual == baseline)
                }
            }
        }
    }

    private func render(_ view: some View, _ scheme: ColorScheme, _ active: Bool) throws -> Data {
        let storage = UserDefaults(suiteName: "WorkspaceKitTests.Rendering")!
        let preferences = WorkspacePreferences(storage: storage)
        let host = NSHostingView(rootView: view
            .environment(preferences)
            .environment(\.colorScheme, scheme)
            .environment(\.appearsActive, active)
            .frame(width: 320, height: 220))
        host.frame = CGRect(x: 0, y: 0, width: 320, height: 220)
        host.layoutSubtreeIfNeeded()
        let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        let data = try #require(bitmap.representation(using: .png, properties: [:]))
        #expect(data.count > 500)
        return data
    }
}

/// Gives each rendition an equivalent namespace and content.
private struct SurfaceFixture: View {
    let focused: Bool
    let reference: Bool
    @Namespace private var namespace

    var body: some View {
        if reference {
            ReferenceSurface(isFocused: focused, namespace: namespace) { Text("Pane content") }
        } else {
            PaneSurfaceView(isFocused: focused, namespace: namespace) { Text("Pane content") }
        }
    }
}

/// Reference styling without the pane's content sizing or clipping logic.
private struct ReferenceSurface<Content: View>: View {
    let isFocused: Bool
    let namespace: Namespace.ID
    @ViewBuilder var content: Content
    private let id = UUID()

    var body: some View {
        let shape = PaneTheme.shape
        ZStack {
            shape.fill(Color(nsColor: .textBackgroundColor))
                .glassEffect(
                    isFocused ? .clear.interactive(false) : .regular.interactive(false),
                    in: shape
                )
                .glassEffectTransition(.matchedGeometry)
                .glassEffectUnion(id: id, namespace: namespace)
            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
