//
//  ChatMessage.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import Foundation

/// One message of a conversation with the assistant.
///
/// - Its text never starts or ends with blank space, and is never empty: ``init(id:role:text:)``
///   returns `nil` for text that is nothing but blank space.
public nonisolated struct ChatMessage: Identifiable, Equatable, Codable, Sendable {
    public let id: UUID
    /// Whether the message came from the user or the assistant.
    public let role: ChatRole
    /// The trimmed, nonempty content of the message.
    public let text: String

    /// Trims the supplied text and returns nil when it contains only whitespace.
    public init?(id: UUID = UUID(), role: ChatRole, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        self.id = id
        self.role = role
        self.text = trimmed
    }
}
