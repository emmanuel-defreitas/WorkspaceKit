//
//  ChatIcons.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import SFSymbols
import SwiftUI

/// The icons the chat views draw. They are SF Symbols unless an app hands in its own:
///
/// ```swift
/// ChatView()
///     .environment(\.chatIcons, ChatIcons(assistant: .assistant, send: .sendMessage, stop: .stopResponse))
/// ```
public nonisolated struct ChatIcons: Hashable, Sendable {

    /// Stands for the assistant: on its badge, and above an empty chat's greeting.
    public var assistant: Icon
    /// On the composer's button while there is a message to send.
    public var send: Icon
    /// On the composer's button while an answer is on its way.
    public var stop: Icon

    /// Assigns the symbols for assistant identity, sending and stopping.
    public init(
        assistant: Icon = .symbol(.sparkles),
        send: Icon = .symbol(.arrowUp),
        stop: Icon = .symbol(.stop)
    ) {
        self.assistant = assistant
        self.send = send
        self.stop = stop
    }
}

extension EnvironmentValues {

    /// The icons of the chat views under this view.
    @Entry public var chatIcons = ChatIcons()
}
