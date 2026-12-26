//
//  View+SidebarRowTitle.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import WorkspaceCore
import SwiftUI

/// A row's title: plain text, or a field while its pane is being renamed.
///
/// It keeps the rules of ``TabTitleView``:
/// - The text reports where it sits in the row, so ``SidebarRowView`` can tell a double-click
///   on the title from one elsewhere on the row.
/// - Return keeps the new name. Escape, or clicking away, leaves the name as it was.
/// - A blank name leaves the title as it was.
struct SidebarRowTitleView: View {
    let title: String
    let isSelected: Bool
    let isEditing: Bool
    /// Called with the text's frame in the row's coordinate space.
    let onFrameChange: (CGRect) -> Void
    /// Called with the new name when Return is pressed.
    let onCommit: (String) -> Void
    let onCancel: () -> Void

    /// The name being typed.
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        if isEditing {
            TextField("Pane Name", text: $draft)
                .textFieldStyle(.plain)
                .focused($isFocused)
                .onSubmit { onCommit(draft) }
                .onExitCommand { if $isFocused.wrappedValue { isFocused = false } else { onCancel() } }
                .onAppear {
                    draft = title
                    isFocused = true
                }
                .onChange(of: isFocused) { _, focused in
                    if !focused { onCommit(draft) }
                }
        } else {
            Text(title)
                .foregroundStyle(isSelected ? .primary : .secondary)
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .named(SidebarRowView.space))
                } action: { frame in
                    onFrameChange(frame)
                }
        }
    }
}
