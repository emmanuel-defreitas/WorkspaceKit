//
//  MultiPressModifier.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

#if os(macOS)
import SwiftUI

/// Runs an action when a key is pressed several times in a row, for the shortcuts SwiftUI's
/// `keyboardShortcut` can't take.
///
/// - A modifier key is watched wherever the view is on screen.
/// - Any other key is watched only while the view, or something in it, has keyboard focus.
struct MultiPressModifier: ViewModifier {
    let key: ActionKey
    let action: () -> Void
    @State private var detector: MultiPressDetector

    init(key: ActionKey, count: Int, action: @escaping () -> Void) {
        self.key = key
        self.action = action
        _detector = State(initialValue: MultiPressDetector(count: count))
    }

    func body(content: Content) -> some View {
        if let modifier = key.eventModifiers {
            content.onModifierKeysChanged(mask: modifier, initial: false) { old, new in
                guard new.contains(modifier), !old.contains(modifier) else { return }
                _ = registerPress()
            }
        } else if let keyEquivalent = key.keyEquivalent {
            content.onKeyPress(keyEquivalent, phases: .down) { _ in
                // Earlier presses pass through, so the key still types while it's counted.
                registerPress() ? .handled : .ignored
            }
        } else {
            content
        }
    }

    /// Counts a press, runs the action when it completes the multi-press, and says whether
    /// it did.
    private func registerPress() -> Bool {
        guard detector.press(at: ProcessInfo.processInfo.systemUptime) else { return false }
        action()
        return true
    }
}

extension View {

    /// Runs an action when a multi-press shortcut is pressed. A shortcut of any other kind
    /// is left to ``actionShortcut(_:)``, and does nothing here.
    @ViewBuilder
    public func onMultiPress(
        _ shortcut: ActionShortcut?,
        perform action: @escaping () -> Void
    ) -> some View {
        if case .multiPress(let key, let count) = shortcut?.kind {
            modifier(MultiPressModifier(key: key, count: count, action: action))
        } else {
            self
        }
    }
}
#endif
