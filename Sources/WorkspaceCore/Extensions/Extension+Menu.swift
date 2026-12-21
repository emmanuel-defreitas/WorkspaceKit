//
//  Extension+Menu.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import WorkspaceUI
import SwiftUI

/// Menus whose label is a title and one of the app's icons, the way
/// `Menu(_:systemImage:content:)` pairs a title with an SF Symbol.
///
/// ```swift
/// Menu("Move to", icon: .moveToWorkspace) {
///     Button("New Workspace", icon: .newWorkspace) { }
/// }
/// ```
public extension Menu where Label == SwiftUI.Label<Text, Image> {

    /// Creates a menu with a localized title and an icon.
    ///
    /// - Parameters:
    ///   - titleKey: The key for the menu's localized title.
    ///   - icon: The icon drawn beside the title.
    ///   - content: The menu's items.
    init(_ titleKey: LocalizedStringKey, icon: Icon, @ViewBuilder content: () -> Content) {
        self.init(titleKey, systemImage: icon.symbol, content: content)
    }

    /// Creates a menu with a title that's already a string, and an icon.
    ///
    /// - Parameters:
    ///   - title: The menu's title, shown as it is.
    ///   - icon: The icon drawn beside the title.
    ///   - content: The menu's items.
    @_disfavoredOverload
    init(_ title: some StringProtocol, icon: Icon, @ViewBuilder content: () -> Content) {
        self.init(title, systemImage: icon.symbol, content: content)
    }
}
