//
//  Extension+Button.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import WorkspaceUI
import SwiftUI

/// Buttons whose label is a title and one of the app's icons, the way
/// `Button(_:systemImage:action:)` pairs a title with an SF Symbol.
///
/// ```swift
/// Button("New Tab", icon: .newTab) { controller.newTab() }
/// Button("Close Tab", icon: .close, role: .destructive) { controller.closeTab() }
/// Button(.newTab) { controller.newTab() }
/// ```
///
/// - A button made from an ``WorkspaceAction`` takes its title, icon and sound from it.
/// - These are for menu items. The icon is drawn as its SF Symbol (`Icon/symbol`), the
///   only kind of icon a menu shows. For a button drawn in a window, use `ButtonView`.
/// - The label is a `Label`, so the button's style and its container decide whether the
///   title, the icon or both are drawn.
/// - The title is what VoiceOver reads, so give one even when only the icon shows.
public extension Button where Label == SwiftUI.Label<Text, Image> {

    /// Creates a button with a localized title and an icon.
    ///
    /// - Parameters:
    ///   - titleKey: The key for the button's localized title.
    ///   - icon: The icon drawn beside the title.
    ///   - sound: The cue played as the button is pressed. `nil` plays nothing.
    ///   - role: What the button does, such as `.destructive`. `nil` is an ordinary button.
    ///   - action: What to do when the button is pressed.
    init(
        _ titleKey: LocalizedStringKey,
        icon: Icon,
        sound: ActionSound? = nil,
        role: ButtonRole? = nil,
        action: @escaping @MainActor () -> Void
    ) {
        self.init(titleKey, systemImage: icon.symbol, role: role) { sound?.play(); action() }
    }

    /// Creates a button with a title that's already a string, and an icon.
    ///
    /// - Parameters:
    ///   - title: The button's title, shown as it is.
    ///   - icon: The icon drawn beside the title.
    ///   - sound: The cue played as the button is pressed. `nil` plays nothing.
    ///   - role: What the button does, such as `.destructive`. `nil` is an ordinary button.
    ///   - action: What to do when the button is pressed.
    @_disfavoredOverload
    init(
        _ title: some StringProtocol,
        icon: Icon,
        sound: ActionSound? = nil,
        role: ButtonRole? = nil,
        action: @escaping @MainActor () -> Void
    ) {
        self.init(title, systemImage: icon.symbol, role: role) { sound?.play(); action() }
    }

    /// Creates a button for one of the app's actions, with its title, icon and sound.
    ///
    /// - Parameters:
    ///   - appAction: The action the button offers.
    ///   - role: What the button does, such as `.destructive`. `nil` is an ordinary button.
    ///   - action: What to do when the button is pressed.
    init(_ appAction: WorkspaceAction, role: ButtonRole? = nil, action: @escaping @MainActor () -> Void) {
        self.init(appAction.title, systemImage: appAction.icon.symbol, role: role) {
            appAction.sound.play()
            action()
        }
    }
}
