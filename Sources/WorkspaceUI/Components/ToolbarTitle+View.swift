//
//  ToolbarTitle+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// A title drawn in the window's toolbar, with an optional line under it: what
/// `navigationTitle` and `navigationSubtitle` would draw if the window showed its title.
///
/// ```swift
/// ToolbarItem(placement: .navigation) {
///     ToolbarTitleView(title: "Home", subtitle: "Where you left off")
/// }
/// .sharedBackgroundVisibility(.hidden)
/// ```
///
/// - The window hides its own title, so a title in the toolbar is a toolbar item.
/// - A toolbar item gets its ideal width and nothing else, so the title never wraps or
///   truncates: it takes the width of its text.
/// - It is a header to VoiceOver, read as one element.
public struct ToolbarTitleView: View {
    /// The main label displayed in the toolbar.
    public let title: String
    /// An optional secondary line of context.
    public var subtitle: String?
    /// The optional symbol preceding the title.
    public var icon: Icon?

    /// Combines a toolbar title with an optional subtitle and symbol.
    ///
    /// - Parameters:
    ///   - title: The title.
    ///   - subtitle: A line under the title.
    ///   - icon: An icon before the title.
    public init(title: String, subtitle: String? = nil, icon: Icon? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
    }

    public var body: some View {
        HStack {
            if let icon {
                IconView(icon: icon, variant: .tonal, side: ToolbarTheme.titleIconSize)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.headline)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            .fixedSize()
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
        .padding(.horizontal, ToolbarTheme.titleInset)
    }
}

// MARK: - Preview

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        ToolbarTitleView(title: "Home", subtitle: "Where you left off")
        ToolbarTitleView(title: "Assistant")
    }
    .padding()
}
