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
typealias LuminanceSampleView = NSView
#else
import UIKit

/// The platform view type regions are sampled from.
typealias LuminanceSampleView = UIView
#endif

/// Measures the average Rec. 709 relative luminance of a region of a platform
/// view and classifies it as a `ColorScheme`.
///
/// The sampler reuses a single `CIAreaAverage` filter and a `CIContext` with no
/// working color space, so repeated samples during scrolling stay cheap. Web
/// views render out of process, so they are snapshotted through WebKit's own
/// `takeSnapshot` instead of the display cache.
@MainActor
final class RegionLuminanceSampler {
    private let filter = CIFilter.areaAverage()
    private let context = CIContext(options: [.workingColorSpace: kCFNull!])

    /// Classifies the background behind `viewportRect` as `.dark` or `.light`.
    ///
    /// - Parameters:
    ///   - viewportRect: The region to sample, in top-leading coordinates
    ///     relative to the view's visible bounds.
    ///   - view: The platform view to snapshot.
    ///   - threshold: The relative luminance below which the region counts as
    ///     dark; defaults to `0.5`.
    /// - Returns: The sampled scheme, or `nil` when the region is empty or the
    ///   view could not be snapshotted.
    func scheme(
        of viewportRect: CGRect,
        in view: LuminanceSampleView,
        threshold: Double = 0.5
    ) async -> ColorScheme? {
        let image: CGImage?
        if let webView = view as? WKWebView {
            image = await webSnapshot(of: viewportRect, in: webView)
        } else {
            image = snapshot(of: viewportRect, in: view)
        }
        guard let image else { return nil }
        return scheme(of: image, threshold: threshold, backdropLuminance: backdropLuminance(of: view))
    }

    /// Classifies an already captured image as `.dark` or `.light`.
    ///
    /// - Parameter backdropLuminance: The luminance transparent pixels composite
    ///   over. Scroll content often draws text on a clear background with the
    ///   surface color rendered by a layer beneath the scroll view, so empty
    ///   pixels stand for that surface, not for black.
    /// - Returns: The scheme, or `nil` when the image yields no luminance.
    func scheme(of image: CGImage, threshold: Double = 0.5, backdropLuminance: Double = 1) -> ColorScheme? {
        guard let luminance = averageLuminance(of: image, backdropLuminance: backdropLuminance) else { return nil }
        return luminance < threshold ? .dark : .light
    }

    /// The luminance of the appearance-colored surface behind transparent
    /// content: white under a light appearance, black under a dark one.
    private func backdropLuminance(of view: LuminanceSampleView) -> Double {
        #if os(macOS)
        view.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? 0 : 1
        #else
        view.traitCollection.userInterfaceStyle == .dark ? 0 : 1
        #endif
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

    private func averageLuminance(of image: CGImage, backdropLuminance: Double) -> Double? {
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
        let red = Double(pixel[0]) / 255
        let green = Double(pixel[1]) / 255
        let blue = Double(pixel[2]) / 255
        let alpha = Double(pixel[3]) / 255
        // The bitmap is premultiplied, so the channel averages already carry
        // the content's alpha; what transparency hides is the backdrop.
        let premultiplied = 0.2126 * red + 0.7152 * green + 0.0722 * blue
        return premultiplied + (1 - alpha) * backdropLuminance
    }
}
