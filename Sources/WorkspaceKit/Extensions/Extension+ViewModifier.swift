//
//  Extension+ViewModifier.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/25/26.
//


import SwiftUI
import Inferno
import ActionKit
import WorkspaceCore
import WorkspaceUI

struct GlassyScrollEdgeModifier: ViewModifier {
    var edges: Edge.Set
    var height: CGFloat
    var blurRadius: CGFloat
    var maxSampleCount: Int
    var tint: Color
    var tintOpacity: Double

    func body(content: Content) -> some View {
        content
            .variableBlur(
                radius: blurRadius,
                maxSampleCount: maxSampleCount,
                normalizeEdges: true
            ) { geometry, context  in
                if edges.contains(.top) {
                    context.fillTopBlurMask(in: geometry.size, height: height)
                }
                if edges.contains(.bottom) {
                    context.fillBottomBlurMask(in: geometry.size, height: height)
                }
            }
            .overlay(alignment: .top) {
                if edges.contains(.top) {
                    edgeSheen(start: .top, end: .bottom)
                }
            }
            .overlay(alignment: .bottom) {
                if edges.contains(.bottom) {
                    edgeSheen(start: .bottom, end: .top)
                }
            }
    }

    private func edgeSheen(start: UnitPoint, end: UnitPoint) -> some View {
        LinearGradient(
            colors: [tint.opacity(tintOpacity), .clear],
            startPoint: start,
            endPoint: end
        )
        .frame(height: height)
        .allowsHitTesting(false)
    }
}

extension GraphicsContext {
    func fillTopBlurMask(in size: CGSize, height: CGFloat) {
        let rect = CGRect(x: 0, y: 0, width: size.width, height: height)
        fill(
            Path(rect),
            with: .linearGradient(
                Gradient(colors: [.init(nsColor: .controlBackgroundColor), .clear]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: height)
            )
        )
    }

    func fillBottomBlurMask(in size: CGSize, height: CGFloat) {
        let startY = size.height - height
        let rect = CGRect(x: 0, y: startY, width: size.width, height: height)
        fill(
            Path(rect),
            with: .linearGradient(
                Gradient(colors: [.init(nsColor: .controlBackgroundColor), .white]),
                startPoint: CGPoint(x: 0, y: startY),
                endPoint: CGPoint(x: 0, y: size.height)
            )
        )
    }
}

/// Starts scroll content below a pinned pane header and lets it pass under the header's blur.
///
/// The blur itself belongs to the pane, which draws it for every kind of content.
struct PaneScrollEdgeModifier: ViewModifier {
    @Environment(WorkspacePreferences.self) private var preferences: WorkspacePreferences?
    var isActive = true

    func body(content: Content) -> some View {
        content.contentMargins(
            .top,
            isActive && preferences?.headerVisibility == .always ? PaneTheme.headerHeight : 0,
            for: .scrollContent)
    }
}

struct GlassyBackdropEdgeModifier: ViewModifier {
    var edges: Edge.Set
    var height: CGFloat
    var tint: Color
    var tintOpacity: Double

    @Environment(\.dynamicBackgroundScheme) var dynamicColorScheme

    private var bgColor: Color {
        dynamicColorScheme == .dark ? .black : .white
    }

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if edges.contains(.top) {
                    edgeOverlay(start: .top, end: .bottom)
                }
            }
            .overlay(alignment: .bottom) {
                if edges.contains(.bottom) {
                    edgeOverlay(start: .bottom, end: .top)
                }
            }
    }

    private func edgeOverlay(start: UnitPoint, end: UnitPoint) -> some View {
        ZStack {
            PlatformBackdropBlur()
                // The material follows the view's appearance, not the window's,
                // so the blur goes dark whenever the sampled content is dark.
                .environment(\.colorScheme, dynamicColorScheme)
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0.0),
                            .init(color: .black.opacity(0.85), location: 0.35),
                            .init(color: .clear, location: 1.0)
                        ],
                        startPoint: start,
                        endPoint: end
                    )
                }

            // A scrim in the sampled scheme's own color: black over dark
            // content, white over light, so the band reads as the content's
            // surface rather than the system appearance.
            LinearGradient(
                colors: [bgColor.opacity(0.35), .clear],
                startPoint: start,
                endPoint: end
            )

            if tintOpacity > 0 {
                LinearGradient(
                    colors: [tint.opacity(tintOpacity), .clear],
                    startPoint: start,
                    endPoint: end
                )
            }
        }
        .frame(height: height * 1.1)
        .allowsHitTesting(false)
    }
}
