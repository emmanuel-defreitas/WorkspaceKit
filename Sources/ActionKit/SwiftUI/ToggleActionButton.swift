//
//  ToggleActionButton.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// A button for an on/off action, drawn from its ``ToggleActionDescriptor``.
///
/// ```swift
/// ToggleActionButton(ViewModel.showSidebarAction, isOn: model.showSidebar) {
///     model.showSidebar.toggle()
/// }
/// ```
///
/// - The label is the action's, with the icon that stands for the current state.
/// - The description is the tooltip and the accessibility hint.
/// - The shortcut triggers the button when SwiftUI can take it; add
///   ``SwiftUICore/View/onMultiPress(_:perform:)`` for a multi-press.
/// - The action's sound plays on every press.
public struct ToggleActionButton: View {
    private let descriptor: ToggleActionDescriptor
    private let isOn: Bool
    private let usesShortcut: Bool
    private let action: () -> Void

    /// Creates a toggle control that displays the current state and delegates the change to its action.
    ///
    /// - Parameters:
    ///   - descriptor: The action to offer.
    ///   - isOn: The current state, which picks the icon.
    ///   - usesShortcut: Whether the button takes the action's shortcut. Pass `false` when
    ///     something else, such as a menu command, already does.
    ///   - action: What changes the state.
    public init(
        _ descriptor: ToggleActionDescriptor,
        isOn: Bool,
        usesShortcut: Bool = true,
        action: @escaping () -> Void
    ) {
        self.descriptor = descriptor
        self.isOn = isOn
        self.usesShortcut = usesShortcut
        self.action = action
    }

    public var body: some View {
        Button {
            descriptor.sound?.play()
            action()
        } label: {
            Label {
                Text(descriptor.localizedLabel)
            } icon: {
                if let name = descriptor.symbolName(isOn: isOn) {
                    Image(systemName: name)
                }
            }
        }
        .help(help)
        .accessibilityHint(help)
        .actionShortcut(usesShortcut ? descriptor.shortcut : nil)
    }

    /// The description as text, empty when the action has none.
    private var help: Text {
        descriptor.localizedDescription.map { Text($0) } ?? Text(verbatim: "")
    }
}
