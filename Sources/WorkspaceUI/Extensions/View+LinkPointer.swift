//
//  View+LinkPointer.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import SwiftUI

extension View {

    /// Shows the pointing hand while the pointer is on the view, as on a link. Only the Mac
    /// has a pointer whose shape a view can pick, so elsewhere this does nothing.
    @ViewBuilder
    func linkPointer() -> some View {
        #if os(macOS)
        pointerStyle(.link)
        #else
        self
        #endif
    }
}
