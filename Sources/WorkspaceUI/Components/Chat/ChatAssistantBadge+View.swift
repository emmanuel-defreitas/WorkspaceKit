//
//  ChatAssistantBadge+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// The round badge that leads the assistant's messages and its typing indicator. It says
/// nothing to VoiceOver: the message beside it names the assistant.
public struct ChatAssistantBadgeView: View {
    @Environment(\.chatIcons) private var icons

    /// Creates a badge using the assistant icon from the environment.
    public init() {}

    public var body: some View {
        IconView(icon: icons.assistant, variant: .solid, side: ChatTheme.badgeIconSide)
            .foregroundStyle(.secondary)
            .frame(width: ChatTheme.badgeSide, height: ChatTheme.badgeSide)
            .background(ChatTheme.quietFill, in: .circle)
    }
}

#Preview {
    ChatAssistantBadgeView()
        .padding()
}
