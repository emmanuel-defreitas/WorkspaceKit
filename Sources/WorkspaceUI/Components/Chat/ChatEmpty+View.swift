//
//  ChatEmpty+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// What a chat shows before its first message: a greeting, and a few things to ask that
/// send themselves when clicked.
public struct ChatEmptyView: View {
    /// Messages offered as buttons, in the order given.
    private let suggestions: [String]
    /// Called with the suggestion that was clicked.
    private let onPick: (String) -> Void

    @Environment(\.chatIcons) private var icons

    /// Offers prompts to seed an empty conversation.
    ///
    /// - Parameters:
    ///   - suggestions: Messages offered as buttons, in the order given.
    ///   - onPick: Called with the suggestion that was clicked.
    public init(suggestions: [String], onPick: @escaping (String) -> Void) {
        self.suggestions = suggestions
        self.onPick = onPick
    }

    public var body: some View {
        VStack(spacing: ChatTheme.emptySpacing) {
            VStack(spacing: ChatTheme.emptyLineSpacing) {
                IconView(icon: icons.assistant, variant: .duotone, side: ChatTheme.emptyIconSide)
                    .foregroundStyle(.secondary)
                Text("How can I help?")
                    .font(.title3)
                    .fontWeight(.semibold)
                Text("Ask about what you're reading, or start from one of these.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .accessibilityElement(children: .combine)

            VStack(spacing: ChatTheme.emptyLineSpacing) {
                ForEach(suggestions, id: \.self) { suggestion in
                    ButtonView(suggestion, variant: .outline, size: .small) {
                        onPick(suggestion)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ChatEmptyView(suggestions: ["Summarize this document", "Explain this passage"]) { _ in }
        .padding()
        .frame(width: 320, height: 400)
}
