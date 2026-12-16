//
//  View+PaneDropPreview.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceUI
import WorkspaceCore
import SwiftUI

/// Shows where a dragged pane would land: the half of a pane it would take, the pane it would
/// swap with, or a new tab.
struct PaneDropPreview: View {
    @Environment(\.workspaceIcons) private var icons

    let target: PaneDropTarget?
    let geometry: PaneGeometry
    let bounds: CGRect

    var body: some View {
        ZStack(alignment: .topLeading) {
            switch target {
            case let .pane(id, zone):
                if let frame = geometry.panes[id] {
                    let rect = area(of: frame, for: zone)
                    PaneTheme.shape
                        .fill(PaneTheme.dropFill)
                        .strokeBorder(PaneTheme.dropStroke, lineWidth: 1.5)
                        .frame(width: rect.width, height: rect.height)
                        .offset(x: rect.minX, y: rect.minY)
                }
            case .newTab:
                Label { Text("Move to New Tab") } icon: { IconView(icon: icons.resolve(.newTab)) }
                    .font(.callout)
                    .fontWeight(.medium)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.regularMaterial, in: .capsule)
                    .overlay(Capsule().strokeBorder(PaneTheme.dropStroke, lineWidth: 1.5))
                    .frame(width: bounds.width)
                    .offset(y: 10)
            case nil:
                EmptyView()
            }
        }
        .frame(width: bounds.width, height: bounds.height, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// The part of a pane's frame the dragged pane would take.
    private func area(of frame: CGRect, for zone: PaneDropZone) -> CGRect {
        switch zone {
        case .swap: frame
        case .edge(.left): CGRect(x: frame.minX, y: frame.minY, width: frame.width / 2, height: frame.height)
        case .edge(.right): CGRect(x: frame.midX, y: frame.minY, width: frame.width / 2, height: frame.height)
        case .edge(.top): CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: frame.height / 2)
        case .edge(.bottom): CGRect(x: frame.minX, y: frame.midY, width: frame.width, height: frame.height / 2)
        }
    }
}
