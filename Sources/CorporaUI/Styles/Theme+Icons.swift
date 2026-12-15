//
//  Theme+Icons.swift
//  CorporaUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import CoreGraphics

/// Sizes of the app's icons (``IconView``). Jiggicons are drawn on a 24-point square with
/// a 1.5-point line, so an icon's side also sets how heavy its line is.
public enum IconTheme {
    /// Width and height of an icon beside body text.
    public static let side: CGFloat = 18
    /// Width and height of an icon in a toolbar button.
    public static let toolbarSide: CGFloat = 24
    /// How far a bold icon's copies sit from its middle, as a share of its side. Jiggicons
    /// has one line weight, so ``IconView`` thickens a line by drawing it again around itself.
    public static let boldSpread: CGFloat = 0.035
    /// How strong the dimmed shape of a tonal icon is, as on the Jiggicons site.
    public static let tonalOpacity: Double = 0.35
}
