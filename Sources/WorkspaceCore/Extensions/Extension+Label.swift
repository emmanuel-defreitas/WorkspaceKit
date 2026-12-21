//
//  Extension+Label.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import WorkspaceUI
import SwiftUI

/// Labels made of a title and one of the app's icons, the way `Label(_:systemImage:)`
/// pairs a title with an SF Symbol.
///
/// ```swift
/// Label("Move to New Tab", icon: .newTab)
/// ```
///
/// This is for menu items: the icon is drawn as its SF Symbol (`Icon/symbol`), the only
/// kind of icon a menu shows. In a window, give the label an `IconView`.
public extension Label where Title == Text, Icon == Image {

    // Inside `Label`, `Icon` is the label's own icon view, so the app's icon is spelled
    // with its module.

    /// Creates a label with a localized title and an icon.
    ///
    /// - Parameters:
    ///   - titleKey: The key for the label's localized title.
    ///   - icon: The icon drawn beside the title.
    init(_ titleKey: LocalizedStringKey, icon: WorkspaceUI.Icon) {
        self.init(titleKey, systemImage: icon.symbol)
    }

    /// Creates a label with a title that's already a string, and an icon.
    ///
    /// - Parameters:
    ///   - title: The label's title, shown as it is.
    ///   - icon: The icon drawn beside the title.
    @_disfavoredOverload
    init(_ title: some StringProtocol, icon: WorkspaceUI.Icon) {
        self.init(title, systemImage: icon.symbol)
    }
}
