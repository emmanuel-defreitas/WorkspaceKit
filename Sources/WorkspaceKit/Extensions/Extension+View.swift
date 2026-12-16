//
//  Extension+View.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import ActionKit
import SwiftUI
import WorkspaceCore

/// Menu shortcuts shared by workspace controls.
public extension View {
    func shortcut(_ action: WorkspaceAction) -> some View { actionShortcut(action.shortcut) }
}

/// Whether any ancestor view applied ``View/ignoringSafeAreaForPanes()`` (or plain
/// `.ignoreSafeArea()`), so a child can lay itself out against the window's full
/// bounds.
extension EnvironmentValues {
    @Entry var ignoresSafeArea: Bool = false
    /// Combined height of the window's titlebar and toolbar
    @Entry var titlebarHeight: CGFloat = 28

    /// X-coordinate right after the zoom (green) traffic light button
    @Entry var trafficLightsTrailingX: CGFloat = 78
}

/// ViewModifier to retrieve the window title bar height
struct TitleBarHeight: ViewModifier {
    @State var height: CGFloat?

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.safeAreaInsets.top
            } action: {
                if $0 > 0 { height = $0 }
            }
    }
}

// MARK: - Root Measurement Modifier
private struct TitlebarMeasurementModifier: ViewModifier {
    @State private var titlebarHeight: CGFloat = 28
    @State private var trafficLightsX: CGFloat = 78

    func body(content: Content) -> some View {
        content
            .environment(\.titlebarHeight, titlebarHeight)
            .environment(\.trafficLightsTrailingX, trafficLightsX)

            .onGeometryChange(for: CGFloat.self) { proxy in
                // Reads the top safe area inset before ignoring it
                proxy.safeAreaInsets.top
            } action: { topInset in
                if topInset > 0 {
                    titlebarHeight = topInset * 2
                }
            }
            .background(
                WindowAccessor { window in
                    if let zoomButton = window.standardWindowButton(.zoomButton) {
                        let rect = zoomButton.convert(zoomButton.bounds, to: nil)
                        if rect.maxX > 0 {
                            trafficLightsX = rect.maxX
                        }
                    }
                }
            )
            // Extends the view hierarchy into the titlebar region
            .ignoresSafeArea(.container, edges: .top)
            .environment(\.ignoresSafeArea, true)
    }
}

private struct WindowAccessor: NSViewRepresentable {
    var onWindow: (NSWindow) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window { onWindow(window) }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if let window = nsView.window { onWindow(window) }
    }
}

public extension View {
    /// Marks the view as ignoring the safe area for any child that reads
    /// `\.ignoresSafeArea`.
    ///
    /// Wraps the view in `.ignoreSafeArea()` and sets the environment value, so a
    /// descendant can opt in to edge-to-edge layout:
    ///
    ///     WorkspaceContainer()
    ///         .ignoringSafeArea(.toolbar)
    ///
    ///     // Somewhere deeper:
    ///     @Environment(\.ignoresSafeArea) private var ignoresSafeArea
    /// Extends content into the titlebar and injects live titlebar metrics into EnvironmentValues.
    public func ignoresSafeArea(_ regions: SafeAreaRegions) -> some View {
        if regions == .toolbar {
            return modifier(TitlebarMeasurementModifier())
        }
        return ignoresSafeArea(regions)
    }
}

extension SafeAreaRegions {
    public static var toolbar: Self { .init(rawValue: 1 << 0) }
}
