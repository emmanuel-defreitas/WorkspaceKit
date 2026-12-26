//
//  RegionLuminanceSampler.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//


import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

#if os(macOS)
import AppKit
typealias PlatformView = NSView
#else
import UIKit
typealias PlatformView = UIView
#endif

@available(macOS 10.15, *)
public extension PlatformView {

#if os(macOS)
    private var snapshot: CGImage? {
        guard let bitmapRep = self.bitmapImageRepForCachingDisplay(in: self.bounds) else {
            return nil
        }
        self.cacheDisplay(in: self.bounds, to: bitmapRep)
        return bitmapRep.cgImage
    }
    /// Samples a rect in the given platform view's coordinate space and returns `.dark` or `.light`.
    func sampleScheme(area: any CIFilter & CIAreaAverage = CIFilter.areaAverage(), threshold: Double = 0.5) -> ColorScheme? {
        guard self.frame.width > 0, self.frame.height > 0, let cgImage = snapshot else {
            return nil
        }

        let ciImage = CIImage(cgImage: cgImage)
        let context: CIContext = .init(options: [.workingColorSpace: kCFNull!])
        area.inputImage = ciImage
        area.extent = ciImage.extent

        guard let output = area.outputImage else { return nil }

        var bitmap = [UInt8](repeating: 0, count: 4)
        context.render(
            output,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )

        let r = Double(bitmap[0]) / 255.0
        let g = Double(bitmap[1]) / 255.0
        let b = Double(bitmap[2]) / 255.0
        let luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b

        return luminance < threshold ? .dark : .light
    }
#endif
}

@available(iOS 13.0, *)
public extension PlatformView {

    #if os(iOS)
    private func snapshot(rect: CGRect) -> CGImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 0.25
        let renderer = UIGraphicsImageRenderer(bounds: self.frame, format: format)
        let image = renderer.image { _ in
            self.drawHierarchy(in: self.bounds, afterScreenUpdates: false)
        }
        return image.cgImage
    }

    /// Samples a rect in the given platform view's coordinate space and returns `.dark` or `.light`.
    func sampleScheme(area: any CIFilter & CIAreaAverage = CIFilter.areaAverage(), threshold: Double = 0.5) -> ColorScheme? {
        guard self.frame.width > 0, self.frame.height > 0, let cgImage = snapshot else {
            return nil
        }

        let ciImage = CIImage(cgImage: cgImage)
        let context: CIContext = .init(options: [.workingColorSpace: kCFNull!])
        area.inputImage = ciImage
        area.extent = ciImage.extent

        guard let output = area.outputImage else { return nil }

        var bitmap = [UInt8](repeating: 0, count: 4)
        context.render(
            output,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )

        let r = Double(bitmap[0]) / 255.0
        let g = Double(bitmap[1]) / 255.0
        let b = Double(bitmap[2]) / 255.0
        let luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b

        return luminance < threshold ? .dark : .light
    }
#endif
}
