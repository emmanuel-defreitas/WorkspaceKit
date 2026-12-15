//
//  ActionKey+SwiftUI.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// A key as SwiftUI names it.
extension ActionKey {

    /// The key as a SwiftUI modifier, or `nil` for a key that isn't one.
    public var eventModifiers: EventModifiers? {
        switch self {
        case .cmd: .command
        case .shift: .shift
        case .option: .option
        case .control: .control
        case .capsLock: .capsLock
        default: nil
        }
    }

    /// The key as a SwiftUI key equivalent, or `nil` for a modifier.
    public var keyEquivalent: KeyEquivalent? {
        if let character { return KeyEquivalent(character) }
        if let functionKeyNumber {
            // AppKit gives the function keys the private-use characters from U+F704 (F1) on.
            return Unicode.Scalar(0xF704 + UInt32(functionKeyNumber - 1))
                .map { KeyEquivalent(Character($0)) }
        }

        return switch self {
        case .return: .return
        case .tab: .tab
        case .space: .space
        case .delete: .delete
        case .forwardDelete: .deleteForward
        case .escape: .escape
        case .clear: .clear
        case .upArrow: .upArrow
        case .downArrow: .downArrow
        case .leftArrow: .leftArrow
        case .rightArrow: .rightArrow
        case .home: .home
        case .end: .end
        case .pageUp: .pageUp
        case .pageDown: .pageDown
        default: nil
        }
    }
}
