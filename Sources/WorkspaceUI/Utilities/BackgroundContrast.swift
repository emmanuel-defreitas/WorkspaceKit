//
//  BackgroundContrast.swift
//  WorkspaceUI
//

import SwiftUI

/// The WCAG arithmetic that decides whether text over a background should be light or dark.
///
/// Kept free of views, so the decision can be tested on plain numbers.
public nonisolated enum BackgroundContrast {
    /// The relative luminance at which white and black text read equally well. Below it
    /// white has the higher contrast, above it black does.
    public static let crossover = 0.179

    /// How far past the threshold a background has to move before a scheme that's already
    /// showing gives way, so a header over a mid-gray never flickers while it scrolls.
    static let hysteresis = 0.035

    /// The WCAG relative luminance of a gamma-encoded sRGB color, from 0 to 1.
    public static func relativeLuminance(red: Double, green: Double, blue: Double) -> Double {
        0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// The WCAG contrast ratio of two relative luminances, from 1 to 21.
    public static func ratio(_ first: Double, _ second: Double) -> Double {
        (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    /// The scheme whose text reads best over a background: `.dark` takes light text.
    ///
    /// - Parameters:
    ///   - luminance: The background's relative luminance.
    ///   - threshold: The luminance below which the background counts as dark.
    ///   - current: The scheme already showing, which is kept while the background stays
    ///     close to the threshold.
    public static func scheme(
        over luminance: Double,
        threshold: Double = crossover,
        keeping current: ColorScheme? = nil
    ) -> ColorScheme {
        switch current {
        case .dark: luminance < threshold + hysteresis ? .dark : .light
        case .light: luminance < threshold - hysteresis ? .dark : .light
        default: luminance < threshold ? .dark : .light
        }
    }

    private static func linear(_ component: Double) -> Double {
        component <= 0.04045 ? component / 12.92 : pow((component + 0.055) / 1.055, 2.4)
    }
}
