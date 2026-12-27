//
//  RegionLuminanceSamplerTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import CoreGraphics
import SwiftUI
import Testing
@testable import WorkspaceUI

/// Solid images classify by their luminance against the threshold.
@MainActor
struct RegionLuminanceSamplerTests {
    private let sampler = RegionLuminanceSampler()

    /// A solid gray image whose channels all hold `level` (0...1).
    private func solidImage(level: CGFloat) -> CGImage {
        let context = CGContext(
            data: nil,
            width: 8,
            height: 8,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.setFillColor(CGColor(red: level, green: level, blue: level, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        return context.makeImage()!
    }

    @Test func darkImageReadsDark() {
        #expect(sampler.scheme(of: solidImage(level: 0.1)) == .dark)
    }

    @Test func lightImageReadsLight() {
        #expect(sampler.scheme(of: solidImage(level: 0.9)) == .light)
    }

    @Test func blackAndWhiteSitOnOppositeSides() {
        #expect(sampler.scheme(of: solidImage(level: 0)) == .dark)
        #expect(sampler.scheme(of: solidImage(level: 1)) == .light)
    }

    /// A fully transparent 8×8 image.
    private func clearImage() -> CGImage {
        let context = CGContext(
            data: nil,
            width: 8,
            height: 8,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        return context.makeImage()!
    }

    /// Transparent pixels stand for the surface beneath, not for black.
    @Test func transparencyCompositesOverTheBackdrop() {
        #expect(sampler.scheme(of: clearImage(), backdropLuminance: 1) == .light)
        #expect(sampler.scheme(of: clearImage(), backdropLuminance: 0) == .dark)
    }

    /// The threshold decides which side a mid gray falls on.
    @Test func thresholdMovesTheBoundary() {
        let midGray = solidImage(level: 0.4)
        #expect(sampler.scheme(of: midGray, threshold: 0.2) == .light)
        #expect(sampler.scheme(of: midGray, threshold: 0.8) == .dark)
    }
}
