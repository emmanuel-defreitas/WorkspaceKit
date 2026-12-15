//
//  ActionKey+Glyph.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// How a key is written in a menu or a tooltip.
extension ActionKey {

    /// The key as macOS writes it beside a menu item: `⌘`, `W`, `F5`, `↩`.
    public var glyph: String {
        if let character { return String(character).uppercased() }
        if let functionKeyNumber { return "F\(functionKeyNumber)" }

        return switch self {
        case .cmd: "⌘"
        case .shift: "⇧"
        case .option: "⌥"
        case .control: "⌃"
        case .capsLock: "⇪"
        case .return: "↩"
        case .tab: "⇥"
        case .space: "␣"
        case .delete: "⌫"
        case .forwardDelete: "⌦"
        case .escape: "⎋"
        case .clear: "⌧"
        case .upArrow: "↑"
        case .downArrow: "↓"
        case .leftArrow: "←"
        case .rightArrow: "→"
        case .home: "↖"
        case .end: "↘"
        case .pageUp: "⇞"
        case .pageDown: "⇟"
        default: rawValue
        }
    }
}
