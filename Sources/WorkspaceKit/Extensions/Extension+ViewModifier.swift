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
                Gradient(colors: [.white, .clear]),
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
                Gradient(colors: [.clear, .white]),
                startPoint: CGPoint(x: 0, y: startY),
                endPoint: CGPoint(x: 0, y: size.height)
            )
        )
    }
}

struct PaneScrollEdgeModifier: ViewModifier {
    @Environment(WorkspacePreferences.self) private var preferences: WorkspacePreferences?
    private var isActive: Bool

    init() {
        self.isActive = true
    }

    init(isActive: Bool = true) {
        self.isActive = isActive
    }

    func body(content: Content) -> some View {

            content
            .glassyBackdropEdge(.top, height: PaneTheme.headerHeight)



            // The edge effect renders only under a bar with drawn content — plain
            // safe-area padding, and a fully clear bar, are optimized away — so the
            // header band goes in as an imperceptible bar. The interactive header
            // floats above it as an overlay.
//            .safeAreaBar(edge: .top) {
//                if preferences?.headerVisibility == .always {
//                    Color.black.opacity(0.001)
//                        .frame(height: isActive ? PaneTheme.headerHeight : 0)
//                        .animation(.smooth, value: isActive)
//                        .allowsHitTesting(false)
//
//                }
//            }
    }
}


struct GlassyBackdropEdgeModifier: ViewModifier {
    var edges: Edge.Set
    var height: CGFloat
    var tint: Color
    var tintOpacity: Double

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

            if tintOpacity > 0 {
                LinearGradient(
                    colors: [tint.opacity(tintOpacity), .clear],
                    startPoint: start,
                    endPoint: end
                )
            }
        }
        .frame(height: height)
        .allowsHitTesting(false)
    }
}
