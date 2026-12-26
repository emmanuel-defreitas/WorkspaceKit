//
//  Extension+Toggle.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import WorkspaceUI
import SwiftUI

/// Toggles whose label is a title and one of the app's icons, the way
/// `Toggle(_:systemImage:isOn:)` pairs a title with an SF Symbol.
///
/// ```swift
/// Toggle("Fade Inactive Panes", icon: .fadeInactivePanes, isOn: $fadesInactivePanes)
/// Toggle(WorkspacePreferences.fadesInactivePanesAction, icon: .fadeInactivePanes, isOn: $fadesInactivePanes)
/// ```
///
/// - A toggle made from an ActionKit descriptor takes its title from it, and plays its
///   sound each time it is switched by hand.
public extension Toggle where Label == SwiftUI.Label<Text, Image> {

    /// Creates a toggle with a localized title and an icon.
    ///
    /// - Parameters:
    ///   - titleKey: The key for the toggle's localized title.
    ///   - icon: The icon drawn beside the title.
    ///   - isOn: Whether the toggle is on.
    init(_ titleKey: LocalizedStringKey, icon: Icon, isOn: Binding<Bool>) {
        self.init(titleKey, systemImage: icon.symbol, isOn: isOn)
    }

    /// Creates a toggle with a title that's already a string, and an icon.
    ///
    /// - Parameters:
    ///   - title: The toggle's title, shown as it is.
    ///   - icon: The icon drawn beside the title.
    ///   - isOn: Whether the toggle is on.
    @_disfavoredOverload
    init(_ title: some StringProtocol, icon: Icon, isOn: Binding<Bool>) {
        self.init(title, systemImage: icon.symbol, isOn: isOn)
    }

    /// Creates a toggle for an on/off action described with `@ToggleAction`.
    ///
    /// - Parameters:
    ///   - action: The action's descriptor, which gives the title and the sound.
    ///   - icon: The icon drawn beside the title.
    ///   - isOn: Whether the toggle is on.
    init(_ action: ToggleActionDescriptor, icon: Icon, isOn: Binding<Bool>) {
        self.init(action.localizedLabel, systemImage: icon.symbol, isOn: isOn.playing(action.sound))
    }
}
