import SwiftUI

public extension View {
    /// Adapts the pane's title, description and icon to the content behind them.
    ///
    /// Apply this to the view returned by your pane renderer. Omit the title to
    /// keep the pane's name, or supply a display title without renaming the tab
    /// or sidebar item. The window controls retain their system colors.
    ///
    /// ```swift
    /// WorkspaceView { pane in
    ///     Image(pane.title).resizable().scaledToFill().paneTitle()
    /// }
    /// ```
    func paneTitle(_ title: String? = nil) -> some View {
        preference(key: PaneTitleKey.self, value: PaneTitle(title: title))
    }
}

nonisolated struct PaneTitle: Equatable {
    let title: String?
}

nonisolated struct PaneTitleKey: PreferenceKey {
    static let defaultValue: PaneTitle? = nil

    static func reduce(value: inout PaneTitle?, nextValue: () -> PaneTitle?) {
        if let next = nextValue() { value = next }
    }
}
