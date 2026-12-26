//
//  Theme+Chat.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// Metrics, colors and motion of a chat with the assistant.
public enum ChatTheme {

    // MARK: - Metrics

    /// Space between the chat's edges and what it holds.
    public static let contentInset: CGFloat = 14
    /// Space between one message and the next.
    public static let messageSpacing: CGFloat = 16
    /// Space between the assistant's badge and its text.
    public static let badgeSpacing: CGFloat = 8
    /// Width and height of the round badge beside the assistant's messages.
    public static let badgeSide: CGFloat = 22
    /// Width and height of the icon inside that badge.
    public static let badgeIconSide: CGFloat = 12
    /// Corner radius of a message of your own.
    public static let bubbleCornerRadius: CGFloat = 14
    /// Space between a bubble's edge and its text, across and down.
    public static let bubblePadding = CGSize(width: 12, height: 8)
    /// The least room left free beside a bubble, so it never spans the whole chat.
    public static let bubbleMinimumGutter: CGFloat = 36
    /// Corner radius of the composer's field. Its send button is a circle that sits
    /// `composerPadding` inside it, so the two curves stay concentric.
    public static let composerCornerRadius: CGFloat = 18
    /// Space between the composer's edge and its text and button.
    public static let composerPadding: CGFloat = 6
    /// Space before the composer's text, which has no button on that side.
    public static let composerTextInset: CGFloat = 8
    /// The most lines the composer grows to before its text scrolls.
    public static let composerLineLimit = 6
    /// Width and height of the icon above an empty chat's greeting.
    public static let emptyIconSide: CGFloat = 28
    /// Space between an empty chat's greeting and its suggestions.
    public static let emptySpacing: CGFloat = 14
    /// Space between the lines of the greeting, and between one suggestion and the next.
    public static let emptyLineSpacing: CGFloat = 6
    /// Width and height of one dot of the typing indicator.
    public static let typingDotSide: CGFloat = 5
    /// Space between the typing indicator's dots.
    public static let typingDotSpacing: CGFloat = 4

    // MARK: - Colors

    /// Fill of a message of your own.
    public static let userBubbleFill = Color.accentColor.opacity(0.16)
    /// Fill of the assistant's badge and of the composer's field.
    public static let quietFill = Color.primary.opacity(0.06)
    /// Hairline around the composer's field.
    public static let composerStroke = Color.primary.opacity(0.08)

    // MARK: - Motion

    /// A message settling into the conversation.
    public static let messageAnimation: Animation = .smooth(duration: 0.32)
    /// How far below its place a new message starts.
    public static let messageRise: CGFloat = 10
    /// One step of the typing indicator, from one dot to the next.
    public static let typingStep: Animation = .easeInOut(duration: 0.35)
    /// How faint a dot of the typing indicator is while it isn't the lit one.
    public static let typingRestOpacity = 0.3
    /// How long the stand-in answer takes, while no model is connected.
    public static let placeholderAnswerDelay: Duration = .milliseconds(900)
}
