//
//  Extension+Picker.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import WorkspaceUI
import SwiftUI

/// Pickers whose label is a title and one of the app's icons, the way
/// `Picker(_:systemImage:selection:content:)` pairs a title with an SF Symbol.
///
/// ```swift
/// Picker("Animation Style", icon: .animationStyle, selection: $motion) {
///     ForEach(PaneMotion.allCases) { Text($0.title).tag($0) }
/// }
/// ```
public extension Picker where Label == SwiftUI.Label<Text, Image> {

    /// Creates a picker with a localized title and an icon.
    ///
    /// - Parameters:
    ///   - titleKey: The key for the picker's localized title.
    ///   - icon: The icon drawn beside the title.
    ///   - selection: The value picked.
    ///   - content: The values to pick from.
    init(
        _ titleKey: LocalizedStringKey,
        icon: Icon,
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.init(titleKey, systemImage: icon.symbol, selection: selection, content: content)
    }

    /// Creates a picker with a title that's already a string, and an icon.
    ///
    /// - Parameters:
    ///   - title: The picker's title, shown as it is.
    ///   - icon: The icon drawn beside the title.
    ///   - selection: The value picked.
    ///   - content: The values to pick from.
    @_disfavoredOverload
    init(
        _ title: some StringProtocol,
        icon: Icon,
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.init(title, systemImage: icon.symbol, selection: selection, content: content)
    }
}
