//
//  Enum+PaneHeaderVisibility.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// When a pane shows its header: Rex's "Pane headers" setting.
nonisolated public enum PaneHeaderVisibility: String, Codable, Sendable, CaseIterable, Identifiable {
    /// The header takes a strip along the top of every pane.
    case always
    /// The header floats over the top of the pane while the pointer is over it.
    case onHover
    /// No header. Panes still split, zoom, and close from their menu and the keyboard.
    case hidden

    public var id: Self { self }

    /// The label for this visibility mode in the Pane Headers picker.
    public var title: LocalizedStringKey {
        switch self {
        case .always: "Always"
        case .onHover: "On Hover"
        case .hidden: "Never"
        }
    }
}
