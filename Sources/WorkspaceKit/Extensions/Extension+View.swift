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
}

extension SafeAreaRegions {
    /// Extends the workspace into the window toolbar using the workspace safe-area modifier.
    public static var toolbar: Self { .init(rawValue: 1 << 0) }
}
