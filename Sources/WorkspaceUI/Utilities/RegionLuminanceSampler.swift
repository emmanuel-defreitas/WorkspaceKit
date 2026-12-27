//
//  RegionLuminanceSampler.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//

import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI
import WebKit

#if os(macOS)
import AppKit

/// The platform view type regions are sampled from.
package typealias LuminanceSampleView = NSView
#else
import UIKit

/// The platform view type regions are sampled from.
package typealias LuminanceSampleView = UIView
#endif

/// Measures the average WCAG relative luminance of a region of a platform view and
/// classifies it as a `ColorScheme`.
///
/// Content is often drawn on a clear background. What the region leaves clear is filled with
/// the document background, since a snapshot alone would read clear pixels as black.
///
/// The sampler reuses a single `CIAreaAverage` filter and a `CIContext` with no
/// working color space, so repeated samples during scrolling stay cheap. Web
/// views render out of process, so they are snapshotted through WebKit's own
/// `takeSnapshot` instead of the display cache.
@MainActor
package final class RegionLuminanceSampler {
    private let filter = CIFilter.areaAverage()
    private let context = CIContext(options: [.workingColorSpace: kCFNull!])

    package init() {}

    /// Classifies the background behind `viewportRect` as `.dark` or `.light`.
    ///
    /// - Parameters:
    ///   - viewportRect: The region to sample, in top-leading coordinates
    ///     relative to the view's visible bounds.
    ///   - view: The platform view to snapshot.
    ///   - threshold: The relative luminance below which the region counts as dark.
    ///   - current: The scheme already showing, kept while the region is near the threshold.
    /// - Returns: The sampled scheme, or `nil` when the region is empty or the
    ///   view could not be snapshotted.
    func scheme(
        of viewportRect: CGRect,
        in view: LuminanceSampleView,
        threshold: Double = BackgroundContrast.crossover,
        keeping current: ColorScheme? = nil
    ) async -> ColorScheme? {
        guard let luminance = await luminance(of: viewportRect, in: view) else { return nil }
        return BackgroundContrast.scheme(over: luminance, threshold: threshold, keeping: current)
    }

    /// The relative luminance of a region of a view, averaged the way a blur averages it.
    package func luminance(
        of viewportRect: CGRect,
        in view: LuminanceSampleView
    ) async -> Double? {
        let image: CGImage?
        if let webView = view as? WKWebView {
            image = await webSnapshot(of: viewportRect, in: webView)
        } else {
            image = snapshot(of: viewportRect, in: view)
        }
        return image.flatMap { averageLuminance(of: $0, over: Self.documentBackground(of: view)) }
    }

    // MARK: - Snapshots

    /// Web content is composited out of process, so the display cache renders
    /// it blank; WebKit's snapshot API captures the committed frame instead.
    private func webSnapshot(of viewportRect: CGRect, in webView: WKWebView) async -> CGImage? {
        let rect = viewportRect.intersection(CGRect(origin: .zero, size: webView.bounds.size))
        guard !rect.isEmpty else { return nil }
        let configuration = WKSnapshotConfiguration()
        configuration.rect = rect
        configuration.afterScreenUpdates = false
        configuration.snapshotWidth = NSNumber(value: max(1, Double(rect.width) / 4))
        let image = await withCheckedContinuation { continuation in
            webView.takeSnapshot(with: configuration) { image, _ in
                continuation.resume(returning: image)
            }
        }
        #if os(macOS)
        return image?.cgImage(forProposedRect: nil, context: nil, hints: nil)
        #else
        return image?.cgImage
        #endif
    }

    #if os(macOS)
    private func snapshot(of viewportRect: CGRect, in view: NSView) -> CGImage? {
        let bounds = view.bounds
        var rect = viewportRect.offsetBy(dx: bounds.minX, dy: 0)
        // Viewport coordinates are top-leading; AppKit's origin is bottom-left
        // unless the view is flipped.
        rect.origin.y = view.isFlipped
            ? bounds.minY + viewportRect.minY
            : bounds.maxY - viewportRect.maxY
        rect = rect.intersection(bounds)
        guard !rect.isEmpty,
              let bitmap = view.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
        view.cacheDisplay(in: rect, to: bitmap)
        return bitmap.cgImage
    }
    #else
    private func snapshot(of viewportRect: CGRect, in view: UIView) -> CGImage? {
        let bounds = view.bounds
        let rect = viewportRect
            .offsetBy(dx: bounds.minX, dy: bounds.minY)
            .intersection(bounds)
        guard !rect.isEmpty else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 0.25
        let renderer = UIGraphicsImageRenderer(bounds: rect, format: format)
        let image = renderer.image { _ in
            view.drawHierarchy(in: bounds, afterScreenUpdates: false)
        }
        return image.cgImage
    }
    #endif

    // MARK: - Luminance

    /// What shows wherever a view leaves its background clear, in the view's own appearance.
    private static func documentBackground(of view: LuminanceSampleView) -> SIMD3<Double> {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        #if os(macOS)
        view.effectiveAppearance.performAsCurrentDrawingAppearance {
            let color = NSColor.textBackgroundColor.usingColorSpace(.sRGB)
            color?.getRed(&red, green: &green, blue: &blue, alpha: nil)
        }
        #else
        UIColor.systemBackground.resolvedColor(with: view.traitCollection)
            .getRed(&red, green: &green, blue: &blue, alpha: nil)
        #endif
        return SIMD3(red, green, blue)
    }

    private func averageLuminance(of image: CGImage, over backing: SIMD3<Double>) -> Double? {
        let input = CIImage(cgImage: image)
        filter.inputImage = input
        filter.extent = input.extent
        guard let output = filter.outputImage else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        context.render(
            output,
            toBitmap: &pixel,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )
        // The average is premultiplied, so the backing fills in for the missing alpha.
        let clear = 1 - Double(pixel[3]) / 255
        func component(_ index: Int) -> Double {
            min(Double(pixel[index]) / 255 + clear * backing[index], 1)
        }
        return BackgroundContrast.relativeLuminance(red: component(0), green: component(1), blue: component(2))
    }
}
