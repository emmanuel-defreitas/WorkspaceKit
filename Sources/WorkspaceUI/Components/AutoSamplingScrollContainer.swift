//
//  AutoSamplingScrollContainer.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//

import SwiftUI

/// Wraps a `ScrollView` and its floating overlays, samples the luminance of the
/// scroll content beneath a detection region, and publishes the result through
/// `\.dynamicBackgroundScheme` so overlays can adapt their foreground contrast.
///
/// Sampling runs once after the first layout and is throttled while scrolling.
/// Only the scroll content layer is captured — never the floating overlays above
/// it — so an overlay's own appearance can't feed back into the measurement.
struct AutoSamplingScrollContainer<Content: View>: View {
    private let detectionRect: CGRect?
    private let threshold: Double
    private let content: Content

    @State private var sampler = RegionLuminanceSampler()
    @State private var scheduler: BackgroundSchemeSampleScheduler
    @State private var surface: BackgroundSampleSurface?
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
    ///     as dark; defaults to `0.5`.
    ///   - content: The `ScrollView` and any floating overlays above it.
    init(
        detectionRect: CGRect? = nil,
        sampleInterval: TimeInterval = 0.12,
        threshold: Double = 0.5,
        @ViewBuilder content: () -> Content
    ) {
        self.detectionRect = detectionRect
        self.threshold = threshold
        _scheduler = State(initialValue: BackgroundSchemeSampleScheduler(minimumInterval: sampleInterval))
        self.content = content()
    }

    var body: some View {
        content
            .background(BackgroundSampleProbe(
                resolution: .scrollContent,
                onSurfaceChange: { surface = $0 },
                onScrollActivity: { scheduler.request(sample) }
            ))
            .onScrollGeometryChange(for: CGRect.self) { geometry in
                geometry.visibleRect
            } action: { _, _ in
                scheduler.request(sample)
            }
            .task(id: surface) {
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
                scheduler.request(after: 0.4, sample)
            }
            .onDisappear { scheduler.cancel() }
            .environment(\.dynamicBackgroundScheme, activeScheme ?? colorScheme)
            .preference(key: DynamicBackgroundSchemePreferenceKey.self, value: activeScheme)
    }

    private func sample() {
        guard let surface else { return }
        let region = surface.sampleRegion(detectionRect: detectionRect)
        guard !region.isEmpty else { return }
        Task {
            guard let scheme = await sampler.scheme(of: region, in: surface.view, threshold: threshold),
                  scheme != activeScheme else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                activeScheme = scheme
            }
        }
    }
}
