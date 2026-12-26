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

    func body(content: Content) -> some View {
        content

            .onGeometryChange(for: CGFloat.self) { proxy in
                // Reads the top safe area inset before ignoring it
                proxy.safeAreaInsets.top
            } action: { topInset in
                if topInset > 0 { titlebarHeight = topInset * 2 }
            }
            // Extends the view hierarchy into the titlebar region
            .ignoresSafeArea(.container, edges: .top)
            .environment(\.ignoresSafeArea, true)
            .environment(\.titlebarHeight, titlebarHeight)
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

// MARK: - Pane Scroll Edge Effect
public extension View {
    /// Blurs the top edge of scrollable pane content under a pinned header.
    ///
    /// Apply this to the scroll view a pane renders. While pane headers are pinned, the
    /// pane publishes the header band as a top inset, and the scroll content fades and
    /// blurs as it passes beneath the header. Content without this modifier keeps
    /// rendering full bleed under the header, so photos, web views and other
    /// non-scrolling documents are unaffected.
    ///
    /// ```swift
    /// WorkspaceView { pane in
    ///     ScrollView { Article(pane) }
    ///         .scrollEdgeEffectStyle(.pane)
    /// }
    /// ```
    func scrollEdgeEffectStyle(_ style: ScrollEdgeEffectStyle = .pane, isActive: Bool) -> some View {
        modifier(PaneScrollEdgeModifier(isActive: isActive))
    }

    func scrollEdgeEffectStyle(_ style: ScrollEdgeEffectStyle = .pane) -> some View {
        modifier(PaneScrollEdgeModifier())
    }

    func glassyBackdropEdge(
        _ edges: Edge.Set = [.top],
        height: CGFloat = 100,
        tint: Color = Color(.controlBackgroundColor),
        tintOpacity: Double = 0
    ) -> some View {
        modifier(
            GlassyBackdropEdgeModifier(
                edges: edges,
                height: height,
                tint: tint,
                tintOpacity: tintOpacity
            )
        )
    }

    func glassyScrollEdge(
        _ edges: Edge.Set = [.top, .bottom],
        height: CGFloat = 100,
        blurRadius: CGFloat = 12,
        maxSampleCount: Int = 15,
        tint: Color = .white,
        tintOpacity: Double = 0.25
    ) -> some View {
        modifier(
            GlassyScrollEdgeModifier(
                edges: edges,
                height: height,
                blurRadius: blurRadius,
                maxSampleCount: maxSampleCount,
                tint: tint,
                tintOpacity: tintOpacity
            )
        )
    }
}

public extension ScrollEdgeEffectStyle {
    static var pane: Self { .soft }
}
