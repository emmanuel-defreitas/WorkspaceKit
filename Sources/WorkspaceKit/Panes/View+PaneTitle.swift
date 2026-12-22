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

/// Use the live backdrop as the input to the blend operations. Only the title
/// glyphs are drawn in multiple passes, so scrolling doesn't require capturing
/// the document or updating SwiftUI state. Keep this off the controls and glass.
struct PaneTitleContrast: ViewModifier {
    let enabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            ZStack {
                // Desaturate the pixels under each glyph, then stretch a narrow
                // band of gray (0.45...0.47) to black and white before inverting.
                // Inversion alone leaves mid-gray text on mid-gray backgrounds.
                content.foregroundStyle(.white).blendMode(.color)
                content.foregroundStyle(Color(white: 0.55)).blendMode(.colorBurn)
                    .accessibilityHidden(true)
                content.foregroundStyle(Color(white: 0.96)).blendMode(.colorDodge)
                    .accessibilityHidden(true)
                content.foregroundStyle(.white).blendMode(.difference)
                    .accessibilityHidden(true)
            }
        } else {
            content
        }
    }
}
