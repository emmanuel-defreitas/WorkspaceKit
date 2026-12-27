//
//  View+BackgroundSchemeSampling.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import SwiftUI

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
        threshold: Double = 0.5
    ) -> some View {
        AutoSamplingScrollContainer(
            detectionRect: detectionRect,
            sampleInterval: sampleInterval,
            threshold: threshold
        ) { self }
    }

    /// Adds an action to perform when an `AutoSamplingScrollContainer` or a
    /// `BackgroundSchemeReader` inside this view samples a new background scheme.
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
