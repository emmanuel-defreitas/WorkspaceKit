//
//  ToggleActionDescriptor.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation

/// Everything the interface needs to offer an on/off action: its name, its icons, its sound
/// and its shortcut. The ``ToggleAction(label:description:icon:sound:shortcut:)`` macro
/// writes one beside the property it's attached to.
///
/// - With several icons, each one ends up standing for `true` or `false`; see
///   ``ActionIconSet/resolvedForToggle``.
/// - A single icon without a value is drawn in both states.
public struct ToggleActionDescriptor: Identifiable, Hashable, Sendable {
    /// The name of the property the action toggles, such as `showSidebar`.
    public let id: String
    /// What the action is called in a menu, on a button, to VoiceOver or in a tip.
    public let label: String
    /// A longer line for a tooltip, an accessibility hint or a tutorial.
    public let description: String?
    /// The symbols the action is drawn with, each with the state it stands for.
    public let icons: ActionIconSet<Bool>
    /// The sound to play when the action runs.
    public let sound: ActionSound?
    /// The keyboard gesture the host can assign to this toggle, if any.
    public let shortcut: ActionShortcut?

    /// Describes a switchable setting independently of its current value.
    public init(
        id: String,
        label: String,
        description: String? = nil,
        icon: ActionIconSet<Bool>? = nil,
        sound: ActionSound? = nil,
        shortcut: ActionShortcut? = nil
    ) {
        self.id = id
        self.label = label
        self.description = description
        self.icons = (icon ?? []).resolvedForToggle
        self.sound = sound
        self.shortcut = shortcut
    }

    // MARK: - Icons

    /// The icon for a state, or `nil` when none stands for it.
    public func icon(isOn: Bool) -> ActionIcon<Bool>? {
        icons.icon(for: isOn)
    }

    /// The SF Symbol name for a state, or `nil` when no icon stands for it.
    public func symbolName(isOn: Bool) -> String? {
        icon(isOn: isOn)?.name
    }

    // MARK: - Localization

    /// The label, looked up in the app's string catalog with the label itself as the key.
    public var localizedLabel: LocalizedStringResource {
        LocalizedStringResource(String.LocalizationValue(label))
    }

    /// The description, looked up in the app's string catalog with itself as the key.
    public var localizedDescription: LocalizedStringResource? {
        description.map { LocalizedStringResource(String.LocalizationValue($0)) }
    }
}
