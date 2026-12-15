//
//  Extension+View.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import ActionKit
import SwiftUI
import WorkspaceCore

/// Menu shortcuts shared by workspace controls.
public extension View {
    func shortcut(_ action: WorkspaceAction) -> some View { actionShortcut(action.shortcut) }
}
