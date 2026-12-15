//
//  ActionShortcutTests.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import SwiftUI
import Testing

/// How a list of keys is read, written and handed to SwiftUI.
@Suite struct ActionShortcutTests {

    @Test func readsModifiersAndAKeyAsAChord() {
        let shortcut: ActionShortcut = [.key(.w), .key(.shift), .key(.cmd)]

        #expect(shortcut.kind == .chord(key: .w, modifiers: [.shift, .cmd]))
        #expect(shortcut.displayString == "⇧⌘W")
        #expect(shortcut.keyboardShortcut == KeyboardShortcut("w", modifiers: [.command, .shift]))
    }

    @Test func readsASingleKey() {
        let shortcut: ActionShortcut = .key(.escape)

        #expect(shortcut.kind == .chord(key: .escape, modifiers: []))
        #expect(shortcut.keyboardShortcut == KeyboardShortcut(.escape, modifiers: []))
    }

    @Test func readsARepeatedKeyAsAMultiPressAndIgnoresTheRest() {
        let shortcut: ActionShortcut = [.key(.cmd), .key(.shift), .key(.shift), .key(.w), .key(.shift)]

        #expect(shortcut.kind == .multiPress(key: .shift, count: 3))
        #expect(shortcut.displayString == "⇧⇧⇧")
        #expect(shortcut.keyboardShortcut == nil)
    }

    @Test func hasNoKeyboardShortcutForModifiersAlone() {
        let shortcut: ActionShortcut = [.key(.cmd), .key(.option)]

        #expect(shortcut.kind == .chord(key: nil, modifiers: [.option, .cmd]))
        #expect(shortcut.keyboardShortcut == nil)
    }

    @Test func everyKeyIsAModifierOrHasAKeyEquivalent() {
        for key in ActionKey.allCases {
            #expect(key.isModifier == (key.eventModifiers != nil), "\(key)")
            #expect(key.isModifier == (key.keyEquivalent == nil), "\(key)")
            #expect(!key.glyph.isEmpty)
        }
    }

    @Test func namesFunctionKeys() {
        #expect(ActionKey.f.functionKeyNumber == nil)
        #expect(ActionKey.forwardDelete.functionKeyNumber == nil)
        #expect(ActionKey.f12.functionKeyNumber == 12)
        #expect(ActionKey.f12.glyph == "F12")
    }

    @Test func firesOnEnoughQuickPresses() {
        var detector = MultiPressDetector(count: 2, interval: 0.5)

        #expect(detector.press(at: 0) == false)
        #expect(detector.press(at: 0.3) == true)
        // The run starts again once it fires.
        #expect(detector.press(at: 0.4) == false)
        // A slow press starts it again too.
        #expect(detector.press(at: 2) == false)
        #expect(detector.press(at: 2.2) == true)
    }
}
