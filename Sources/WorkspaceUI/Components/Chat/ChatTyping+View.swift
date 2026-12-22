//
//  ChatTyping+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// Three dots beside the assistant's badge, lit one after the other while an answer is on
/// its way. Under Reduce Motion the dots stay still.
public struct ChatTypingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let dots = [0, 1, 2]

    /// Creates the progress indicator shown while a response is pending.
    public init() {}

    public var body: some View {
        HStack(spacing: ChatTheme.badgeSpacing) {
            ChatAssistantBadgeView()
            if reduceMotion {
                row(lit: nil)
            } else {
                PhaseAnimator(Self.dots) { lit in
                    row(lit: lit)
                } animation: { _ in
                    ChatTheme.typingStep
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The assistant is answering")
    }

    /// The dots, with one of them lit. `nil` draws them all alike.
    private func row(lit: Int?) -> some View {
        HStack(spacing: ChatTheme.typingDotSpacing) {
            ForEach(Self.dots, id: \.self) { dot in
                Circle()
                    .frame(width: ChatTheme.typingDotSide, height: ChatTheme.typingDotSide)
                    .opacity(lit == dot ? 1 : ChatTheme.typingRestOpacity)
            }
        }
        .foregroundStyle(.secondary)
    }
}

#Preview {
    ChatTypingView()
        .padding()
        .frame(width: 320)
}
