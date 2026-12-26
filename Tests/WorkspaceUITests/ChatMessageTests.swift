//
//  ChatMessageTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import WorkspaceUI
import Testing

/// The rules a ``ChatMessage`` keeps about its text.
@Suite struct ChatMessageTests {

    @Test func blankTextMakesNoMessage() {
        #expect(ChatMessage(role: .user, text: "") == nil)
        #expect(ChatMessage(role: .user, text: " \n\t ") == nil)
    }

    @Test func textIsTrimmed() throws {
        let message = try #require(ChatMessage(role: .assistant, text: "  Hello.\n"))
        #expect(message.text == "Hello.")
        #expect(message.role == .assistant)
    }
}
