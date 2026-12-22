//
//  Model+Pane.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceUI
import Foundation

/// One tile of a workspace tab: what Rex calls a block.
///
/// A pane only describes itself here. Where it sits is the job of ``PaneLayout``, and what it
/// shows is the job of the view that renders it.
nonisolated public struct Pane: Identifiable, Equatable, Codable, Sendable {
    public let id: UUID
    /// Shown in the pane's header, its tab, and the sidebar.
    public var title: String
    /// What's in the pane, in a line. Shown under the title in the pane's header, beside it in
    /// the sidebar, and as the tooltip of a tab that isn't showing. `nil` shows nothing.
    public var description: String?
    /// The pane's own icon. `nil` draws ``defaultIcon``.
    public var icon: Icon?

    /// The icon of a pane that has none of its own.
    public static let defaultIcon: Icon = .pane
    /// What the default icon turns into while the pointer is on the header's drag area.
    public static let dragIcon: Icon = .paneDrag
    /// The title of a pane that hasn't been given one. Further ones are numbered from 2.
    public static let untitledTitle = "Untitled"

    /// Describes a pane with a persistent ID and the metadata shown by the header and sidebar.
    public init(id: UUID = UUID(), title: String, description: String? = nil, icon: Icon? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
    }

    /// The icon to draw: the pane's own, or the default.
    public var displayIcon: Icon { icon ?? Self.defaultIcon }

    /// "Untitled", then "Untitled 2", "Untitled 3" and so on: the first that isn't in `taken`.
    public static func untitledTitle(avoiding taken: Set<String>) -> String {
        guard taken.contains(untitledTitle) else { return untitledTitle }
        var number = 2
        while taken.contains("\(untitledTitle) \(number)") { number += 1 }
        return "\(untitledTitle) \(number)"
    }
}
