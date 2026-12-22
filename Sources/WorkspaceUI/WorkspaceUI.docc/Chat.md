# Add a conversation pane

Display suggestions, messages, progress and a composer backed by local state.

## Build the view

```swift
import SwiftUI
import WorkspaceUI

struct Conversation: View {
    @State private var draft = ""
    @State private var messages: [ChatMessage] = []

    var body: some View {
        VStack {
            ScrollView {
                if messages.isEmpty {
                    ChatEmptyView(suggestions: ["Compare the two frames"]) {
                        draft = $0
                    }
                }
                ForEach(messages) { message in
                    ChatMessageView(message: message)
                }
            }
            ChatComposerView(text: $draft, isResponding: false,
                canSend: ChatMessage(role: .user, text: draft) != nil,
                onSend: {
                    guard let message = ChatMessage(role: .user, text: draft) else { return }
                    messages.append(message)
                    draft = ""
                },
                onStop: {})
        }
    }
}
```

``ChatMessage`` trims whitespace and rejects empty messages. Keep its ID when updating a message. The user and assistant roles select different presentation. This example stores text locally. Your host supplies any network client or response task.

## Show progress and cancellation

While awaiting a response, show ``ChatTypingView`` and set `isResponding` on ``ChatComposerView``. Connect `onStop` to cancel the host task. Clear progress on cancellation, success or failure. Append a message with role `.assistant` when text arrives.

``ChatAssistantBadgeView`` provides a standalone identity marker. Supply `.environment(\.chatIcons, ChatIcons(assistant: …, send: …, stop: …))` above the conversation to replace its icons. Match surrounding margins and indicators to ``ChatTheme``.
