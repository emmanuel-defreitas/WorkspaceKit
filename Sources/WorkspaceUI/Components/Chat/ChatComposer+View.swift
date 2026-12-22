//
//  ChatComposer+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SwiftUI

/// Where a chat message is written: a field that grows with its text, and one round button
/// that sends the message, or stops the answer while one is on its way.
///
/// - Return sends. Option-Return starts a new line.
/// - The send button is off while there is nothing to send.
public struct ChatComposerView: View {
    /// The message being written.
    @Binding private var text: String
    /// True while an answer is on its way, which turns the send button into a stop button.
    private let isResponding: Bool
    /// False while there is nothing to send, which turns the send button off.
    private let canSend: Bool
    private let onSend: () -> Void
    private let onStop: () -> Void

    @Environment(\.chatIcons) private var icons

    /// Binds a draft and delegates sending and cancellation to the host.
    ///
    /// - Parameters:
    ///   - text: The message being written.
    ///   - isResponding: True while an answer is on its way.
    ///   - canSend: False while there is nothing to send.
    ///   - onSend: Called to send the message.
    ///   - onStop: Called to stop the answer.
    public init(
        text: Binding<String>,
        isResponding: Bool,
        canSend: Bool,
        onSend: @escaping () -> Void,
        onStop: @escaping () -> Void
    ) {
        self._text = text
        self.isResponding = isResponding
        self.canSend = canSend
        self.onSend = onSend
        self.onStop = onStop
    }

    public var body: some View {
        HStack(alignment: .bottom, spacing: ChatTheme.composerPadding) {
            TextField("Ask anything", text: $text, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.body)
                .lineLimit(1...ChatTheme.composerLineLimit)
                .onSubmit(onSend)
                .padding(.leading, ChatTheme.composerTextInset)
                // Sets one line of text level with the middle of the button beside it.
                .frame(minHeight: ButtonView.Size.small.controlHeight)

            if isResponding {
                ButtonView(icon: icons.stop, label: "Stop", variant: .filled, size: .small, action: onStop)
                    .symbolVariant(.fill)
            } else {
                ButtonView(icon: icons.send, label: "Send", variant: .accent, size: .small, action: onSend)
                    .symbolVariant(.fill)
                    .disabled(!canSend)
            }
        }
        .padding(ChatTheme.composerPadding)
        .background(ChatTheme.quietFill, in: shape)
        .overlay { shape.strokeBorder(ChatTheme.composerStroke) }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: ChatTheme.composerCornerRadius, style: .continuous)
    }
}

#Preview {
    @Previewable @State var text = ""

    ChatComposerView(text: $text, isResponding: false, canSend: !text.isEmpty, onSend: {}, onStop: {})
        .padding()
        .frame(width: 320)
}
