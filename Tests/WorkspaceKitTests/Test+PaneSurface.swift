import AppKit
import SwiftUI
import Testing
import WorkspaceCore
import WorkspaceKit

@MainActor
struct PaneSurfaceTests {
    @Test func threeRowsKeepTheirAssignedHeightWithTallContent() {
        let first = Pane(title: "First")
        var tab = WorkspaceTab(pane: first)
        tab.split(first.id, toward: .right, adding: Pane(title: "Right"), autobalance: true)
        tab.split(first.id, toward: .bottom, adding: Pane(title: "Bottom"), autobalance: true)
        tab.split(first.id, toward: .top, adding: Pane(title: "Top"), autobalance: true)
        let bounds = CGRect(x: 0, y: 0, width: 844, height: 584)
        let geometry = tab.layout.geometry(in: bounds, gap: PaneTheme.gap)
        let preferences = WorkspacePreferences(storage: UserDefaults(suiteName: "WorkspaceKitTests.PaneSurface")!)
        let host = NSHostingController(rootView: TallDocument().environment(preferences))

        let column = geometry.panes.values.filter { $0.minX == 0 }
        #expect(column.count == 3)
        for frame in column {
            let measured = host.sizeThatFits(in: frame.size)
            #expect(abs(measured.height - frame.height) < 1)
        }
    }

    private struct TallDocument: View {
        @Namespace private var namespace

        var body: some View {
            PaneSurfaceView(isFocused: false, namespace: namespace) {
                Color.clear.frame(minHeight: 223)
            }
        }
    }
}
