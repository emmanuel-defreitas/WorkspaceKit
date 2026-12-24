//
//  Extension+View.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import ActionKit
import SwiftUI
import WorkspaceCore
import WorkspaceUI

/// Menu shortcuts shared by workspace controls.
public extension View {
    /// Installs the keyboard shortcut described by a workspace action when it has one.
    func shortcut(_ action: WorkspaceAction) -> some View { actionShortcut(action.shortcut) }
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
                if topInset > 0 { titlebarHeight = topInset * 2 }
            }
            .background(
                WindowAccessor { window in
                    if let zoomButton = window.standardWindowButton(.zoomButton) {
                        let rect = zoomButton.convert(zoomButton.bounds, to: nil)
                        if rect.maxX > 0 { trafficLightsX = rect.maxX }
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
    /// Extends content into the title bar and measures the window controls.
    ///
    /// Apply `.ignoresSafeArea(.toolbar)` to the workspace root. For ordinary SwiftUI
    /// safe areas, use the overload that includes the `edges` argument.
    func ignoresSafeArea(_ regions: SafeAreaRegions) -> some View {
        if regions == .toolbar {
            return modifier(TitlebarMeasurementModifier())
        }
        return ignoresSafeArea(regions)
    }
        /// Wrap your ScrollView + floating overlays in this container modifier.
        /// `detectionYRange` defines the vertical band (in container coordinates) that triggers the switch.
        func trackDynamicBackgroundScheme(
            default defaultScheme: ColorScheme = .light,
            detectionYRange: ClosedRange<CGFloat> = 0...60
        ) -> some View {
            modifier(DynamicBackgroundSchemeContainer(
                defaultScheme: defaultScheme,
                detectionYRange: detectionYRange
            ))
        }

        /// Tag a section or card inside the ScrollView with its visual brightness.
        func backgroundScheme(_ scheme: ColorScheme) -> some View {
            modifier(DynamicBackgroundSchemeReporter(scheme: scheme))
        }
}

private struct DynamicBackgroundSchemeContainer: ViewModifier {
    let defaultScheme: ColorScheme
    let detectionYRange: ClosedRange<CGFloat>
    @State private var activeScheme: ColorScheme?

    func body(content: Content) -> some View {
        content
            .coordinateSpace(name: "DynamicSchemeScrollSpace")
            .environment(\.scrollDetectionZone, detectionYRange)
            .onPreferenceChange(DynamicBackgroundSchemePreferenceKey.self) { newScheme in
                if let newScheme, newScheme != activeScheme {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        activeScheme = newScheme
                    }
                }
            }
            .environment(\.backgroundScheme, activeScheme ?? defaultScheme)
    }
}

private struct DynamicBackgroundSchemeReporter: ViewModifier {
    let scheme: ColorScheme
    @Environment(\.scrollDetectionZone) private var detectionZone
    @State private var isIntersecting = false

    func body(content: Content) -> some View {
        // Copy the main-actor environment value into a local so the
        // Sendable geometry transform closure captures a plain value.
        let zone = detectionZone
        return content
            .onGeometryChange(for: Bool.self) { proxy in
                let frame = proxy.frame(in: .named("DynamicSchemeScrollSpace"))
                return frame.minY <= zone.upperBound && frame.maxY >= zone.lowerBound
            } action: { intersecting in
                isIntersecting = intersecting
            }
            .preference(
                key: DynamicBackgroundSchemePreferenceKey.self,
                value: isIntersecting ? scheme : nil
            )
    }
}

extension SafeAreaRegions {
    /// Extends the workspace into the window toolbar using the workspace safe-area modifier.
    public static var toolbar: Self { .init(rawValue: 1 << 0) }
}
