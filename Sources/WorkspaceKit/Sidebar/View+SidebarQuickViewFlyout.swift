//
//  View+SidebarQuickViewFlyout.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import WorkspaceCore
import SwiftUI
import TabBarKit

/// Opens and places the ``SidebarQuickView`` of the row whose icon the pointer rests on,
/// with the timing of ``TabQuickViewDropdown``.
///
/// - The panel opens after the pointer has rested on an icon for a moment, so passing down
///   the sidebar doesn't flash it. Once one is open, moving to another icon switches at once.
/// - It opens to the right of the sidebar, level with its row, and stays inside the workspace.
/// - It lingers after the pointer leaves the icon, long enough to move onto it, and stays
///   while the pointer is on it. Clicking it goes to the pane and closes it.
///
/// Lay it over ``WorkspaceView``, aligned to its top leading corner.
struct SidebarQuickViewFlyout: View {
    @Environment(WorkspaceController.self) private var controller
    @Environment(SidebarStore.self) private var store

    /// The row whose quick view is open.
    @State private var open: SidebarStore.Hover?
    @State private var isPointerOnPanel = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                if let open, let pane = controller.pane(at: open.place) {
                    let height = SidebarTheme.previewPanelHeight
                    let y = min(max(open.rowFrame.midY - height / 2, 0), max(proxy.size.height - height, 0))

                    SidebarQuickView(pane: pane) {
                        controller.showPane(at: open.place)
                    }
                    .onHover { isPointerOnPanel = $0 }
                    .offset(x: open.rowFrame.maxX + SidebarTheme.contentInset + SidebarTheme.previewDistance, y: y)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .leading)))
                    .id(open.place)
                }
            }
        }
        // Runs again, cancelling any wait, each time the pointer moves between an icon, the
        // panel, and neither.
        .task(id: PointerPlace(hover: store.hover, isOnPanel: isPointerOnPanel)) { await update() }
        // The pane was shown, from the panel or otherwise, so its quick view has done its job.
        .onChange(of: controller.focusedPlace) { _, focused in
            if focused == open?.place { close() }
        }
    }

    private var animation: Animation? {
        controller.preferences.animation == nil ? nil : TabQuickViewTheme.animation
    }

    private func update() async {
        if let hover = store.hover {
            if open == nil {
                try? await Task.sleep(for: TabQuickViewTheme.hoverDelay)
                guard !Task.isCancelled else { return }
            }
            withAnimation(animation) { open = hover }
        } else if open != nil, !isPointerOnPanel {
            try? await Task.sleep(for: TabQuickViewTheme.closeDelay)
            guard !Task.isCancelled else { return }
            close()
        }
    }

    private func close() {
        withAnimation(animation) { open = nil }
        // A panel that goes away under the pointer never reports the pointer leaving.
        isPointerOnPanel = false
    }
}

/// Where the pointer is, as far as the quick view cares.
private struct PointerPlace: Equatable {
    let hover: SidebarStore.Hover?
    let isOnPanel: Bool
}
