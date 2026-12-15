//
//  ActionKey.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// A key on the keyboard, for building an ``ActionShortcut``.
///
/// A key that types a character has that character as its raw value; the others have their
/// name.
public enum ActionKey: String, CaseIterable, Hashable, Sendable, Codable {

    // MARK: - Modifiers

    case cmd, shift, option, control, capsLock

    // MARK: - Letters

    case a, b, c, d, e, f, g, h, i, j, k, l, m
    case n, o, p, q, r, s, t, u, v, w, x, y, z

    // MARK: - Digits

    case zero = "0", one = "1", two = "2", three = "3", four = "4"
    case five = "5", six = "6", seven = "7", eight = "8", nine = "9"

    // MARK: - Punctuation

    case minus = "-", equal = "=", leftBracket = "[", rightBracket = "]", backslash = "\\"
    case semicolon = ";", quote = "'", comma = ",", period = ".", slash = "/", backtick = "`"

    // MARK: - Editing and navigation

    case `return`, tab, space, delete, forwardDelete, escape, clear
    case upArrow, downArrow, leftArrow, rightArrow
    case home, end, pageUp, pageDown

    // MARK: - Function keys

    case f1, f2, f3, f4, f5, f6, f7, f8, f9, f10
    case f11, f12, f13, f14, f15, f16, f17, f18, f19, f20

    // MARK: - Queries

    /// The modifier keys, in the order macOS writes them in a menu: ⌃⌥⇧⌘.
    public static let modifiers: [ActionKey] = [.capsLock, .control, .option, .shift, .cmd]

    /// Whether the key is held with another key and types nothing by itself.
    public var isModifier: Bool {
        Self.modifiers.contains(self)
    }

    /// The character the key types without modifiers, or `nil` for a key that types none.
    public var character: Character? {
        rawValue.count == 1 ? rawValue.first : nil
    }

    /// The number of a function key: 1 for F1, up to 20.
    public var functionKeyNumber: Int? {
        guard rawValue.count > 1, rawValue.first == "f" else { return nil }
        return Int(rawValue.dropFirst())
    }
}
