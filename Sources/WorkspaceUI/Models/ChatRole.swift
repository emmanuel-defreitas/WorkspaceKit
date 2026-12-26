//
//  ChatRole.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

/// Who wrote a chat message.
public nonisolated enum ChatRole: String, Equatable, Codable, Sendable {
    /// The person using the app.
    case user
    /// The assistant answering them.
    case assistant
}
