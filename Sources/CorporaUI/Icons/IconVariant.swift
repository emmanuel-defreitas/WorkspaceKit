//
//  IconVariant.swift
//  CorporaUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Jiggicons

/// The ways a Jiggicons icon is drawn. The raw value is the variant's name as Jiggicons
/// spells it.
///
/// The Jiggicons Swift package draws four of them. Tonal is on the Jiggicons site but not
/// in the package, so it is made from the solid drawing.
public nonisolated enum IconVariant: String, CaseIterable, Hashable, Codable, Sendable {
    /// Drawn as a line.
    case outline
    /// Drawn as a filled shape.
    case solid
    /// The outline over a light fill.
    case duotone
    /// Frosted glass over dark pieces, in its own fixed colors.
    case glass
    /// The solid icon with one of its shapes dimmed, for an icon made of two shapes.
    case tonal

    /// The same variant as the Jiggicons package names it.
    var jiggicon: JiggiconVariant {
        switch self {
        case .outline: .outline
        case .solid: .solid
        case .duotone: .duotone
        case .glass: .glass
        // Tonal is the solid drawing, with a shape dimmed in the icon's data.
        case .tonal: .solid
        }
    }
}
