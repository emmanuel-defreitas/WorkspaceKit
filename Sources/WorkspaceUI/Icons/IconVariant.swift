//
//  IconVariant.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// The ways an icon is drawn.
public nonisolated enum IconVariant: String, CaseIterable, Hashable, Codable, Sendable {
    /// Drawn as a line.
    case outline
    /// Drawn as a filled shape.
    case solid
    /// The outline, drawn in hierarchical layers.
    case duotone
    /// The filled shape, drawn in hierarchical layers.
    case tonal
}
