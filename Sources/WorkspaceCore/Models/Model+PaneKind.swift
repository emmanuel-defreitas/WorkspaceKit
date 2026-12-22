//
//  Model+PaneKind.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import Foundation

/// What kind of pane a view is, saved with the workspace layout.
///
/// A kind is a stable identifier the host registers with a renderer. Panes opened
/// through ``WorkspaceController/openPane(of:title:icon:toward:)`` remember their kind across launches,
/// while panes opened through the split buttons keep the tab's default kind.
nonisolated public struct PaneKind: Hashable, Codable, Sendable, RawRepresentable, CustomStringConvertible {
    public let rawValue: String

    public init(rawValue: String) { self.rawValue = rawValue }

    /// The kind the tab's panes use when they have none of their own: the untitled
    /// placeholder.
    public init() { self.init(rawValue: "untitled") }

    public var description: String { rawValue }
}
