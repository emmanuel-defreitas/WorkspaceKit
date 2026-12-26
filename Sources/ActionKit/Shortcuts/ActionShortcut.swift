//
//  ActionShortcut.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// The keys that trigger an action: one `.key`, or a list of them.
///
/// ```swift
/// shortcut: .key(.f5)
/// shortcut: [.key(.cmd), .key(.shift), .key(.w)]   // ⇧⌘W
/// shortcut: [.key(.shift), .key(.shift)]           // press Shift twice
/// ```
///
/// ``kind`` says how the keys are read; ``ActionShortcutKind`` has the rules.
public struct ActionShortcut: Hashable, Sendable {
    /// The keys as they were written.
    public let keys: [ActionKey]
    /// The keys read as a chord or as a multi-press.
    public let kind: ActionShortcutKind

    /// Builds a shortcut from ordered keys, retaining repeats for multi-press detection.
    public init(keys: [ActionKey]) {
        self.keys = keys
        self.kind = ActionShortcutKind(keys: keys)
    }

    /// A shortcut of one key. In a list, each `.key` adds its key to the shortcut.
    public static func key(_ key: ActionKey) -> ActionShortcut {
        ActionShortcut(keys: [key])
    }

    // MARK: - Display

    /// The shortcut as macOS writes it beside a menu item: `⇧⌘W`, or `⇧⇧` for a
    /// multi-press.
    public var displayString: String {
        switch kind {
        case .chord(let key, let modifiers):
            (modifiers + [key].compactMap(\.self)).map(\.glyph).joined()
        case .multiPress(let key, let count):
            String(repeating: key.glyph, count: count)
        }
    }
}

extension ActionShortcut: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: ActionShortcut...) {
        self.init(keys: elements.flatMap(\.keys))
    }
}
