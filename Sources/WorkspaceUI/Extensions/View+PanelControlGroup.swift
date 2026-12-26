//
//  View+PanelControlGroup.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/17/26.
//
import SwiftUI

private struct PanelControlGroupModifier: ViewModifier {
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .environment(\.isPanelControlGroupHovered, isHovered)
            .onHover { isHovered = $0 }
    }
}

extension View {
        /// Tracks hover over a group of traffic light buttons so all icons reveal simultaneously.
    public func panelControlGroup() -> some View {
        modifier(PanelControlGroupModifier())
    }
}
