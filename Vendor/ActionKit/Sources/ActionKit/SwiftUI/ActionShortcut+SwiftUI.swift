//
//  ActionShortcut+SwiftUI.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// A shortcut as SwiftUI takes it.
extension ActionShortcut {

    /// The shortcut for `keyboardShortcut(_:)`. `nil` for a multi-press and for modifiers
    /// alone, which SwiftUI has no shortcut for; see ``SwiftUICore/View/onMultiPress(_:perform:)``.
    public var keyboardShortcut: KeyboardShortcut? {
        guard
            case .chord(let key?, let modifiers) = kind,
            let keyEquivalent = key.keyEquivalent
        else { return nil }

        let held = modifiers.compactMap(\.eventModifiers).reduce(into: EventModifiers()) {
            $0.formUnion($1)
        }
        return KeyboardShortcut(keyEquivalent, modifiers: held)
    }
}

extension View {

    /// Triggers the view's action with a shortcut, when it's one SwiftUI can take: a key
    /// with or without modifiers.
    public func actionShortcut(_ shortcut: ActionShortcut?) -> some View {
        keyboardShortcut(shortcut?.keyboardShortcut)
    }
}
