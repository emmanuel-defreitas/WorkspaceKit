//
//  Enum+PaneMotion.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// How panes and the sidebar move: Rex's "Animation style" setting.
nonisolated public enum PaneMotion: String, Codable, Sendable, CaseIterable, Identifiable {
    /// Settles quickly without bouncing.
    case snappy
    /// Springs with a slight overshoot.
    case natural
    /// Moves panes and the sidebar at once.
    case off

    public var id: Self { self }

    /// The label shown in the Animation Style picker.
    public var title: LocalizedStringKey {
        switch self {
        case .snappy: "Snappy"
        case .natural: "Natural"
        case .off: "Off"
        }
    }

    /// The curve for this style; `nil` changes the layout without animating.
    public var animation: Animation? {
        switch self {
        case .snappy: .snappy(duration: 0.3, extraBounce: 0)
        case .natural: .spring(duration: 0.42, bounce: 0.24)
        case .off: nil
        }
    }
}
