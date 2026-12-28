//
//  BackgroundSampleProbe.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import SwiftUI
import WebKit

#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// How a `BackgroundSampleProbe` chooses the platform surface whose pixels are
/// sampled.
enum BackgroundSampleResolution {
    /// Only an enclosing scroll viewport or web view qualifies. Their snapshots
    /// clip to the viewport and exclude floating overlays layered above them,
    /// so an overlay's own appearance can't feed back into the measurement.
    case scrollContent

    /// A scroll viewport or web view inside the probe's own container when one
    /// exists, otherwise the hosting view, clipped to the probe's frame at
    /// sample time. The fallback snapshot includes everything drawn in that
    /// frame, overlays included.
    case scrollContentOrHost
}

/// The platform surface a probe resolved, with the probe kept alongside so the
/// sampled region can be converted into the surface's coordinates at sample
/// time rather than at resolve time.
struct BackgroundSampleSurface: Equatable {
    /// The view whose pixels are sampled.
    let view: LuminanceSampleView
    /// The probe's backing view, which marks the content's frame.
    let probe: LuminanceSampleView
    /// True when `view` is the hosting fallback rather than a scroll or web
    /// surface, so samples must clip to the probe's frame.
    let isHostFallback: Bool

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.view === rhs.view && lhs.probe === rhs.probe && lhs.isHostFallback == rhs.isHostFallback
    }

    /// The region to sample, in top-leading coordinates of `view`'s bounds.
    ///
    /// A scroll or web surface samples its whole viewport, narrowed by
    /// `detectionRect`. The hosting fallback samples the probe's frame, and
    /// `detectionRect` is then relative to that frame.
    @MainActor
    func sampleRegion(detectionRect: CGRect?) -> CGRect {
        let viewport = CGRect(origin: .zero, size: view.bounds.size)
        guard isHostFallback else {
            return (detectionRect ?? viewport).intersection(viewport)
        }
        let frame = probeFrameTopLeading
        guard let detectionRect else { return frame.intersection(viewport) }
        return detectionRect
            .offsetBy(dx: frame.minX, dy: frame.minY)
            .intersection(frame)
            .intersection(viewport)
    }

    /// The probe's frame in `view`, converted to top-leading coordinates as
    /// `RegionLuminanceSampler` expects them.
    @MainActor
    private var probeFrameTopLeading: CGRect {
        let rect = probe.convert(probe.bounds, to: view)
        let bounds = view.bounds
        #if os(macOS)
        if view.isFlipped {
            return rect.offsetBy(dx: -bounds.minX, dy: -bounds.minY)
        }
        return CGRect(
            x: rect.minX - bounds.minX,
            y: bounds.maxY - rect.maxY,
            width: rect.width,
            height: rect.height
        )
        #else
        return rect.offsetBy(dx: -bounds.minX, dy: -bounds.minY)
        #endif
    }
}

#if os(macOS)
/// Invisible representable that resolves the platform surface to sample. It
/// also reports scroll-wheel activity, since AppKit-backed scrolling (text
/// views, web views) never reaches `onScrollGeometryChange`.
struct BackgroundSampleProbe: NSViewRepresentable {
    let resolution: BackgroundSampleResolution
    let onSurfaceChange: (BackgroundSampleSurface?) -> Void
    let onScrollActivity: () -> Void

    func makeNSView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.resolution = resolution
        view.onSurfaceChange = onSurfaceChange
        view.onScrollActivity = onScrollActivity
        return view
    }

    func updateNSView(_ nsView: ProbeView, context: Context) {
        nsView.resolution = resolution
        nsView.onSurfaceChange = onSurfaceChange
        nsView.onScrollActivity = onScrollActivity
    }

    final class ProbeView: NSView {
        var resolution: BackgroundSampleResolution = .scrollContent
        var onSurfaceChange: ((BackgroundSampleSurface?) -> Void)?
        var onScrollActivity: (() -> Void)?
        private var scrollMonitor: Any?
        private var loadObservation: NSKeyValueObservation?

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if window == nil {
                if let scrollMonitor { NSEvent.removeMonitor(scrollMonitor) }
                scrollMonitor = nil
                loadObservation = nil
            } else if scrollMonitor == nil {
                scrollMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                    MainActor.assumeIsolated { self?.onScrollActivity?() }
                    return event
                }
            }
            // Resolve outside the current layout pass.
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let surface = resolveSampleSurface()
                observeLoading(of: surface?.view)
                onSurfaceChange?(surface)
            }
        }

        /// A web page paints well after layout settles, so a sample taken too
        /// early catches the loading flash; resample whenever the page's
        /// loading state changes.
        private func observeLoading(of view: NSView?) {
            loadObservation = nil
            guard let webView = view as? WKWebView else { return }
            loadObservation = webView.observe(\.isLoading) { [weak self] _, _ in
                DispatchQueue.main.async {
                    MainActor.assumeIsolated { self?.onScrollActivity?() }
                }
            }
        }

        private func resolveSampleSurface() -> BackgroundSampleSurface? {
            switch resolution {
            case .scrollContent:
                var ancestor = superview
                while let current = ancestor {
                    if let surface = firstSampleSurface(in: current) {
                        return BackgroundSampleSurface(view: surface, probe: self, isHostFallback: false)
                    }
                    ancestor = current.superview
                }
                return nil
            case .scrollContentOrHost:
                if let container = superview,
                   let surface = firstSampleSurface(in: container) {
                    return BackgroundSampleSurface(view: surface, probe: self, isHostFallback: false)
                }
                var root: NSView = self
                while let superview = root.superview { root = superview }
                guard root !== self else { return nil }
                return BackgroundSampleSurface(view: root, probe: self, isHostFallback: true)
            }
        }

        private func firstSampleSurface(in root: NSView) -> NSView? {
            var queue: [NSView] = [root]
            while !queue.isEmpty {
                let view = queue.removeFirst()
                guard view !== self else { continue }
                if let scrollView = view as? NSScrollView, belongsToProbe(scrollView) {
                    return scrollView.contentView
                }
                if view is WKWebView, belongsToProbe(view) { return view }
                queue.append(contentsOf: view.subviews)
            }
            return nil
        }

        /// True when the candidate lies mostly within the probe's own frame.
        ///
        /// SwiftUI backs its whole hierarchy with one hosting view, so a walk
        /// from the probe's superview spans the entire window: without this
        /// check, a scroll view in a neighboring pane could stand in for the
        /// content. A surface qualifies only when at least half of its area
        /// overlaps the probe, which also rejects a window-wide scroll view
        /// that merely encloses the probe.
        private func belongsToProbe(_ candidate: NSView) -> Bool {
            let probeFrame = convert(bounds, to: nil)
            // Not laid out yet; fall back to accepting the surface.
            guard !probeFrame.isEmpty else { return true }
            let candidateFrame = candidate.convert(candidate.bounds, to: nil)
            guard !candidateFrame.isEmpty else { return false }
            let overlap = probeFrame.intersection(candidateFrame)
            guard !overlap.isEmpty else { return false }
            return overlap.width * overlap.height
                >= 0.5 * candidateFrame.width * candidateFrame.height
        }
    }
}
#else
/// Invisible representable that resolves the platform surface to sample.
struct BackgroundSampleProbe: UIViewRepresentable {
    let resolution: BackgroundSampleResolution
    let onSurfaceChange: (BackgroundSampleSurface?) -> Void
    let onScrollActivity: () -> Void

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.isUserInteractionEnabled = false
        view.resolution = resolution
        view.onSurfaceChange = onSurfaceChange
        view.onScrollActivity = onScrollActivity
        return view
    }

    func updateUIView(_ uiView: ProbeView, context: Context) {
        uiView.resolution = resolution
        uiView.onSurfaceChange = onSurfaceChange
        uiView.onScrollActivity = onScrollActivity
    }

    final class ProbeView: UIView {
        var resolution: BackgroundSampleResolution = .scrollContent
        var onSurfaceChange: ((BackgroundSampleSurface?) -> Void)?
        var onScrollActivity: (() -> Void)?
        private var loadObservation: NSKeyValueObservation?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil { loadObservation = nil }
            // Resolve outside the current layout pass.
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let surface = resolveSampleSurface()
                observeLoading(of: surface?.view)
                onSurfaceChange?(surface)
            }
        }

        /// A web page paints well after layout settles, so a sample taken too
        /// early catches the loading flash; resample whenever the page's
        /// loading state changes.
        private func observeLoading(of view: UIView?) {
            loadObservation = nil
            guard let webView = view as? WKWebView else { return }
            loadObservation = webView.observe(\.isLoading) { [weak self] _, _ in
                DispatchQueue.main.async {
                    MainActor.assumeIsolated { self?.onScrollActivity?() }
                }
            }
        }

        private func resolveSampleSurface() -> BackgroundSampleSurface? {
            switch resolution {
            case .scrollContent:
                var ancestor = superview
                while let current = ancestor {
                    if let surface = firstSampleSurface(in: current) {
                        return BackgroundSampleSurface(view: surface, probe: self, isHostFallback: false)
                    }
                    ancestor = current.superview
                }
                return nil
            case .scrollContentOrHost:
                if let container = superview,
                   let surface = firstSampleSurface(in: container) {
                    return BackgroundSampleSurface(view: surface, probe: self, isHostFallback: false)
                }
                var root: UIView = self
                while let superview = root.superview { root = superview }
                guard root !== self else { return nil }
                return BackgroundSampleSurface(view: root, probe: self, isHostFallback: true)
            }
        }

        private func firstSampleSurface(in root: UIView) -> UIView? {
            var queue: [UIView] = [root]
            while !queue.isEmpty {
                let view = queue.removeFirst()
                guard view !== self else { continue }
                if let scrollView = view as? UIScrollView, belongsToProbe(scrollView) {
                    return scrollView
                }
                if view is WKWebView, belongsToProbe(view) { return view }
                queue.append(contentsOf: view.subviews)
            }
            return nil
        }

        /// True when the candidate lies mostly within the probe's own frame.
        ///
        /// SwiftUI backs its whole hierarchy with one hosting view, so a walk
        /// from the probe's superview spans the entire window: without this
        /// check, a scroll view in a neighboring pane could stand in for the
        /// content. A surface qualifies only when at least half of its area
        /// overlaps the probe, which also rejects a window-wide scroll view
        /// that merely encloses the probe.
        private func belongsToProbe(_ candidate: UIView) -> Bool {
            let probeFrame = convert(bounds, to: nil)
            // Not laid out yet; fall back to accepting the surface.
            guard !probeFrame.isEmpty else { return true }
            let candidateFrame = candidate.convert(candidate.bounds, to: nil)
            guard !candidateFrame.isEmpty else { return false }
            let overlap = probeFrame.intersection(candidateFrame)
            guard !overlap.isEmpty else { return false }
            return overlap.width * overlap.height
                >= 0.5 * candidateFrame.width * candidateFrame.height
        }
    }
}
#endif
