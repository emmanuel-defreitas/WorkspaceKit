//
//  ChatMessage+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// One message of a chat.
///
/// - A message of your own is a tinted bubble on the trailing side.
/// - The assistant's is plain text across the chat, led by a small badge
///   (``ChatAssistantBadgeView``), so a long answer reads like a page and not like a bubble.
/// - Its text can be selected and copied.
public struct ChatMessageView: View {
    private let message: ChatMessage

    /// Displays one message using the alignment and styling for its role.
    public init(message: ChatMessage) {
        self.message = message
    }

    public var body: some View {
        switch message.role {
        case .user:
            text
                .padding(.horizontal, ChatTheme.bubblePadding.width)
                .padding(.vertical, ChatTheme.bubblePadding.height)
                .background(ChatTheme.userBubbleFill, in: bubbleShape)
                .padding(.leading, ChatTheme.bubbleMinimumGutter)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityLabel("You: \(message.text)")
        case .assistant:
            HStack(alignment: .top, spacing: ChatTheme.badgeSpacing) {
                ChatAssistantBadgeView()
                text
                    // Sets one line of text level with the middle of the badge.
                    .frame(minHeight: ChatTheme.badgeSide)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Assistant: \(message.text)")
        }
    }

    private var text: some View {
        Text(verbatim: message.text)
            .font(.body)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var bubbleShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: ChatTheme.bubbleCornerRadius, style: .continuous)
    }
}

#Preview {
    VStack(spacing: ChatTheme.messageSpacing) {
        if let question = ChatMessage(role: .user, text: "What is this passage about?") {
            ChatMessageView(message: question)
        }
        if let answer = ChatMessage(role: .assistant, text: "It opens the letter with a greeting, then gives thanks for its readers.") {
            ChatMessageView(message: answer)
        }
    }
    .padding()
    .frame(width: 320)
}
