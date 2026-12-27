//
//  AutoSamplingScrollContainer.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//

import SwiftUI
import WebKit

#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Wraps a `ScrollView` and its floating overlays, samples the luminance of the
/// scroll content beneath a detection region, and publishes the result through
/// `\.dynamicBackgroundScheme` so overlays can adapt their foreground contrast.
///
/// Sampling runs once after the first layout and is throttled while scrolling.
/// Only the scroll content layer is captured — never the floating overlays above
/// it — so an overlay's own appearance can't feed back into the measurement.
struct AutoSamplingScrollContainer<Content: View>: View {
    private let detectionRect: CGRect?
    private let sampleInterval: TimeInterval
    private let threshold: Double
    private let content: Content

    @State private var sampler = RegionLuminanceSampler()
    @State private var scrollTarget: LuminanceSampleView?
    @State private var lastSampleTime = Date.distantPast
    @State private var pendingSample: Task<Void, Never>?
    /// `nil` until a sample has succeeded, so consumers can fall back to the
    /// system scheme instead of a guessed default.
    @State private var activeScheme: ColorScheme?
    @Environment(\.colorScheme) private var colorScheme

    /// Creates a container that tracks the background scheme of its scroll content.
    ///
    /// - Parameters:
    ///   - detectionRect: The region of the visible scroll viewport to sample,
    ///     in top-leading viewport coordinates. `nil` samples the whole viewport.
    ///   - sampleInterval: The minimum time between samples while scrolling;
    ///     defaults to `0.12` seconds.
    ///   - threshold: The relative luminance below which the background counts
    ///     as dark; defaults to the point where white and black text read equally well.
    ///   - content: The `ScrollView` and any floating overlays above it.
    init(
        detectionRect: CGRect? = nil,
        sampleInterval: TimeInterval = 0.12,
        threshold: Double = BackgroundContrast.crossover,
        @ViewBuilder content: () -> Content
    ) {
        self.detectionRect = detectionRect
        self.sampleInterval = sampleInterval
        self.threshold = threshold
        self.content = content()
    }

    var body: some View {
        content
            .background(ScrollLayerProbe(
                onTargetChange: { scrollTarget = $0 },
                onScrollActivity: { scheduleSample() }
            ))
            .onScrollGeometryChange(for: CGRect.self) { geometry in
                geometry.visibleRect
            } action: { _, _ in
                scheduleSample()
            }
            .task(id: scrollTarget.map(ObjectIdentifier.init)) {
                // Sample after the first layout, then again shortly after, so
                // content that renders asynchronously (web pages) is caught.
                for delay in [50, 600, 1_600] {
                    try? await Task.sleep(for: .milliseconds(delay))
                    guard !Task.isCancelled else { return }
                    sample()
                }
            }
            .onChange(of: colorScheme) {
                // The content re-renders for the new appearance; resample once
                // it has settled.
                pendingSample?.cancel()
                pendingSample = Task {
                    try? await Task.sleep(for: .milliseconds(400))
                    guard !Task.isCancelled else { return }
                    sample()
                }
            }
            .onDisappear { pendingSample?.cancel() }
            .environment(\.dynamicBackgroundScheme, activeScheme ?? colorScheme)
            .preference(key: DynamicBackgroundSchemePreferenceKey.self, value: activeScheme)
    }

    private func scheduleSample() {
        let elapsed = Date().timeIntervalSince(lastSampleTime)
        if elapsed >= sampleInterval {
            sample()
        } else {
            pendingSample?.cancel()
            pendingSample = Task {
                try? await Task.sleep(for: .seconds(sampleInterval - elapsed))
                guard !Task.isCancelled else { return }
                sample()
            }
        }
    }

    private func sample() {
        lastSampleTime = Date()
        guard let scrollTarget else { return }
        let viewport = CGRect(origin: .zero, size: scrollTarget.bounds.size)
        let region = (detectionRect ?? viewport).intersection(viewport)
        guard !region.isEmpty else { return }
        Task {
            guard let scheme = await sampler.scheme(
                of: region, in: scrollTarget, threshold: threshold, keeping: activeScheme),
                  scheme != activeScheme else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                activeScheme = scheme
            }
        }
    }
}

public extension View {
    /// Samples the luminance of the enclosed scroll content and publishes the
    /// result through `\.dynamicBackgroundScheme`.
    ///
    /// Apply this to a `ScrollView` together with its floating overlays; the
    /// overlays then read `@Environment(\.dynamicBackgroundScheme)` to adapt
    /// their foreground contrast.
    ///
    /// - Parameters:
    ///   - detectionRect: The region of the visible scroll viewport to sample,
    ///     in top-leading viewport coordinates. `nil` samples the whole viewport.
    ///   - sampleInterval: The minimum time between samples while scrolling.
    ///   - threshold: The relative luminance below which the background counts as dark.
    func autoSampleBackgroundScheme(
        detectionRect: CGRect? = nil,
        sampleInterval: TimeInterval = 0.12,
        threshold: Double = BackgroundContrast.crossover
    ) -> some View {
        AutoSamplingScrollContainer(
            detectionRect: detectionRect,
            sampleInterval: sampleInterval,
            threshold: threshold
        ) { self }
    }

    /// Adds an action to perform when an `AutoSamplingScrollContainer` inside
    /// this view samples a new background scheme.
    ///
    /// Use this on an ancestor of the scroll content, such as a pane, that sits
    /// outside the container and so can't read `\.dynamicBackgroundScheme`.
    ///
    /// ```swift
    /// content
    ///     .onScrollBackgroundSchemeChange { scheme in
    ///         sampledScheme = scheme
    ///     }
    /// ```
    ///
    /// - Parameter action: Called with the latest sampled scheme, or `nil`
    ///   when no container below has sampled yet.
    func onScrollBackgroundSchemeChange(
        perform action: @escaping (ColorScheme?) -> Void
    ) -> some View {
        onPreferenceChange(DynamicBackgroundSchemePreferenceKey.self, perform: action)
    }
}

/// Bubbles the sampled background scheme up to ancestors that sit outside an
/// `AutoSamplingScrollContainer` — such as a pane header — which cannot read the
/// `\.dynamicBackgroundScheme` environment injected inside it.
///
/// `nil` means no container below has sampled yet.
public struct DynamicBackgroundSchemePreferenceKey: PreferenceKey {
    public static let defaultValue: ColorScheme? = nil

    public static func reduce(value: inout ColorScheme?, nextValue: () -> ColorScheme?) {
        if let next = nextValue() { value = next }
    }
}

// MARK: - Scroll Layer Probe

#if os(macOS)
/// Invisible representable that resolves the platform surface to sample: the
/// enclosing `NSScrollView`'s clip view, or a `WKWebView`, both of which clip to
/// the viewport and exclude floating overlays layered above them. It also
/// reports scroll-wheel activity, since AppKit-backed scrolling (text views,
/// web views) never reaches `onScrollGeometryChange`.
private struct ScrollLayerProbe: NSViewRepresentable {
    let onTargetChange: (NSView?) -> Void
    let onScrollActivity: () -> Void

    func makeNSView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.onTargetChange = onTargetChange
        view.onScrollActivity = onScrollActivity
        return view
    }

    func updateNSView(_ nsView: ProbeView, context: Context) {
        nsView.onTargetChange = onTargetChange
        nsView.onScrollActivity = onScrollActivity
    }
}

private final class ProbeView: NSView {
    var onTargetChange: ((NSView?) -> Void)?
    var onScrollActivity: (() -> Void)?
    private var scrollMonitor: Any?

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil {
            if let scrollMonitor { NSEvent.removeMonitor(scrollMonitor) }
            scrollMonitor = nil
        } else if scrollMonitor == nil {
            scrollMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                MainActor.assumeIsolated { self?.onScrollActivity?() }
                return event
            }
        }
        // Resolve outside the current layout pass.
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            onTargetChange?(resolveSampleSurface())
        }
    }

    private func resolveSampleSurface() -> NSView? {
        var ancestor = superview
        while let current = ancestor {
            if let surface = Self.firstSampleSurface(in: current, skipping: self) {
                return surface
            }
            ancestor = current.superview
        }
        return nil
    }

    private static func firstSampleSurface(in root: NSView, skipping probe: NSView) -> NSView? {
        var queue: [NSView] = [root]
        while !queue.isEmpty {
            let view = queue.removeFirst()
            guard view !== probe else { continue }
            if let scrollView = view as? NSScrollView { return scrollView.contentView }
            if view is WKWebView { return view }
            queue.append(contentsOf: view.subviews)
        }
        return nil
    }
}
#else
/// Invisible representable that resolves the platform surface to sample: the
/// enclosing `UIScrollView` or `WKWebView`, whose snapshots contain only scroll
/// content and exclude floating overlays layered above them.
private struct ScrollLayerProbe: UIViewRepresentable {
    let onTargetChange: (UIView?) -> Void
    let onScrollActivity: () -> Void

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.isUserInteractionEnabled = false
        view.onTargetChange = onTargetChange
        return view
    }

    func updateUIView(_ uiView: ProbeView, context: Context) {
        uiView.onTargetChange = onTargetChange
    }
}

private final class ProbeView: UIView {
    var onTargetChange: ((UIView?) -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        // Resolve outside the current layout pass.
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            onTargetChange?(resolveSampleSurface())
        }
    }

    private func resolveSampleSurface() -> UIView? {
        var ancestor = superview
        while let current = ancestor {
            if let surface = Self.firstSampleSurface(in: current, skipping: self) {
                return surface
            }
            ancestor = current.superview
        }
        return nil
    }

    private static func firstSampleSurface(in root: UIView, skipping probe: UIView) -> UIView? {
        var queue: [UIView] = [root]
        while !queue.isEmpty {
            let view = queue.removeFirst()
            guard view !== probe else { continue }
            if let scrollView = view as? UIScrollView { return scrollView }
            if view is WKWebView { return view }
            queue.append(contentsOf: view.subviews)
        }
        return nil
    }
}
#endif
