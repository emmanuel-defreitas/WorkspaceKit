//
//  ActionShortcutKind.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// How the keys of an ``ActionShortcut`` are read.
///
/// - A key written more than once makes a multi-press of that many presses. The first such
///   key wins, and every other key is ignored.
/// - Otherwise the keys make a chord: the modifiers, in the order macOS writes them, held
///   with the first key that isn't one. Further keys are ignored.
public enum ActionShortcutKind: Hashable, Sendable {
    /// Modifiers held while a key is pressed. `key` is `nil` when only modifiers were given,
    /// which nothing can trigger.
    case chord(key: ActionKey?, modifiers: [ActionKey])
    /// One key pressed `count` times in a row.
    case multiPress(key: ActionKey, count: Int)

    /// Resolves the first repeated key, or combines modifiers with the first ordinary key.
    public init(keys: [ActionKey]) {
        let repeated = keys.first { key in keys.count { $0 == key } > 1 }
        if let repeated {
            self = .multiPress(key: repeated, count: keys.count { $0 == repeated })
        } else {
            self = .chord(
                key: keys.first { !$0.isModifier },
                modifiers: ActionKey.modifiers.filter(keys.contains)
            )
        }
    }
}
