//
//  View+BackgroundSchemeReader.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import SwiftUI

/// Hands its content the perceived color scheme of what that content draws, so
/// overlays can pick a contrasting foreground.
///
/// The reader samples the luminance of the content's rendered pixels: through
/// an enclosing scroll viewport or web view when the content scrolls, otherwise
/// through the hosting view clipped to the content's frame. A result of `.dark`
/// means the content reads as dark, so overlays should use light foregrounds.
/// Until the first sample lands, the system scheme is handed in. The sampled
/// scheme is also published through `\.dynamicBackgroundScheme` and
/// `DynamicBackgroundSchemePreferenceKey`, so ancestors such as a pane header
/// can adapt with `onScrollBackgroundSchemeChange(perform:)`.
///
/// ```swift
/// struct ContentView: View {
///     var body: some View {
///         BackgroundSchemeReader { scheme in
///             Image("bg-image") // could be any image, dark or light, or any color
///                 .resizable()
///                 .scaledToFit()
///                 .frame(maxWidth: .infinity)
///                 .overlay {
///                     Text("Readable over any image")
///                         .foregroundStyle(scheme == .dark ? .white : .black)
///                 }
///         }
///     }
/// }
/// ```
///
/// > Note: When no scroll or web surface backs the content, the snapshot
/// > includes everything drawn in the content's frame, overlays included. Keep
/// > overlays small relative to the content so they don't sway the average, or
/// > narrow the measurement with `detectionRect`.
public struct BackgroundSchemeReader<Content: View>: View {
    private let detectionRect: CGRect?
    private let threshold: Double
    private let content: (ColorScheme) -> Content

    @State private var sampler = RegionLuminanceSampler()
    @State private var scheduler: BackgroundSchemeSampleScheduler
    @State private var surface: BackgroundSampleSurface?
    /// `nil` until a sample has succeeded, so the system scheme stands in
    /// instead of a guessed default.
    @State private var activeScheme: ColorScheme?
    @Environment(\.colorScheme) private var colorScheme

    /// Creates a reader that tracks the background scheme of its content.
    ///
    /// - Parameters:
    ///   - detectionRect: The region of the content to sample, in top-leading
    ///     coordinates relative to the content's frame. `nil` samples the whole
    ///     content.
    ///   - sampleInterval: The minimum time between samples while the content
    ///     scrolls or moves; defaults to `0.12` seconds.
    ///   - threshold: The relative luminance below which the content counts as
    ///     dark; defaults to `0.5`.
    ///   - content: Builds the view from the sampled scheme.
    public init(
        detectionRect: CGRect? = nil,
        sampleInterval: TimeInterval = 0.12,
        threshold: Double = 0.5,
        @ViewBuilder content: @escaping (ColorScheme) -> Content
    ) {
        self.detectionRect = detectionRect
        self.threshold = threshold
        _scheduler = State(initialValue: BackgroundSchemeSampleScheduler(minimumInterval: sampleInterval))
        self.content = content
    }

    private var resolvedScheme: ColorScheme { activeScheme ?? colorScheme }

    public var body: some View {
        content(resolvedScheme)
            .background(BackgroundSampleProbe(
                resolution: .scrollContentOrHost,
                onSurfaceChange: { surface = $0 },
                onScrollActivity: { scheduler.request(sample) }
            ))
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { _, _ in
                scheduler.request(sample)
            }
            .task(id: surface) {
                // Sample after the first layout, then again shortly after, so
                // content that renders asynchronously (images, web pages) is caught.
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
            .environment(\.dynamicBackgroundScheme, resolvedScheme)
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
