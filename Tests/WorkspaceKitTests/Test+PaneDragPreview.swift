import CoreGraphics
import Testing
import WorkspaceCore
@testable import WorkspaceKit

@MainActor
struct PaneDragPreviewTests {
    private let bounds = CGRect(x: 0, y: 0, width: 1200, height: 800)
    private let a = Pane(title: "A")
    private let b = Pane(title: "B")
    private let c = Pane(title: "C")

    private func preview(_ tab: WorkspaceTab, at point: CGPoint, autobalance: Bool = true) -> PaneDragPreview {
        let drag = PaneDrag(paneID: a.id, startLocation: CGPoint(x: 60, y: 20), location: point)
        return PaneDragPreview(tab: tab, drag: drag, bounds: bounds, autobalance: autobalance)
    }

    @Test func edgesResizeTheNeighborAndReserveTheActualDropFrame() {
        var tab = WorkspaceTab(pane: a)
        tab.split(a.id, toward: .right, adding: b, autobalance: false)
        let original = tab
        let edges: [(PaneEdge, CGPoint)] = [
            (.left, CGPoint(x: 5, y: 400)), (.right, CGPoint(x: 1195, y: 400)),
            (.top, CGPoint(x: 600, y: 5)), (.bottom, CGPoint(x: 600, y: 795))
        ]
        for (edge, point) in edges {
            let result = preview(tab, at: point)
            #expect(result.target == .pane(b.id, .edge(edge)))
            var dropped = tab
            dropped.move(a.id, onto: b.id, zone: .edge(edge), autobalance: true)
            let final = dropped.layout.geometry(in: bounds, gap: PaneTheme.gap)
            #expect(result.geometry.panes[b.id] == final.panes[b.id])
            #expect(result.landingFrame == final.panes[a.id])
            #expect(result.landingFrame?.contains(point) == true)
            #expect(result.geometry.panes[a.id]?.origin == CGPoint(x: point.x - 60, y: point.y - 20))
        }
        #expect(tab == original)
    }

    @Test func aMinimizedPaneIsNeverADropTarget() {
        var tab = WorkspaceTab(pane: a)
        tab.split(a.id, toward: .right, adding: b, autobalance: false)
        tab.split(b.id, toward: .bottom, adding: c, autobalance: false)
        tab.minimize(c.id)
        let result = preview(tab, at: CGPoint(x: 600, y: 795))
        #expect(result.target == .pane(b.id, .edge(.bottom)))
        #expect(result.geometry.panes[c.id] == nil)
    }

    @Test func fastDropOverTheOriginalDividerUsesTheExpandedNeighbor() {
        var tab = WorkspaceTab(pane: a)
        tab.split(a.id, toward: .right, adding: b, autobalance: false)
        let point = CGPoint(x: bounds.midX, y: bounds.midY)
        let original = tab.layout.geometry(in: bounds, gap: PaneTheme.gap)
        #expect(!original.panes.values.contains { $0.contains(point) })
        #expect(preview(tab, at: point).target == .pane(b.id, .swap))
    }

    @Test func swapUsesOriginalSlotsAndCancellationLeavesTheRatioIntact() throws {
        var tab = WorkspaceTab(pane: a)
        tab.split(a.id, toward: .right, adding: b, autobalance: false)
        let split = try #require(tab.layout.geometry(in: bounds, gap: PaneTheme.gap).splits.first)
        tab.setRatio(0.3, ofSplit: split.id)
        let original = tab.layout.geometry(in: bounds, gap: PaneTheme.gap)
        let swap = preview(tab, at: CGPoint(x: 600, y: 400))
        #expect(swap.target == .pane(b.id, .swap))
        #expect(swap.geometry.panes[b.id] == original.panes[a.id])
        #expect(swap.landingFrame == original.panes[b.id])
        let outside = preview(tab, at: CGPoint(x: -20, y: 400))
        #expect(outside.target == nil)
        #expect(outside.landingFrame == nil)
        #expect(outside.geometry.panes[b.id] == bounds)
        #expect(tab.layout.geometry(in: bounds, gap: PaneTheme.gap) == original)
    }

    @Test(arguments: [false, true])
    func nestedPreviewMatchesTheDropAndNewTabRemoval(autobalance: Bool) {
        var tab = WorkspaceTab(pane: a)
        tab.split(a.id, toward: .right, adding: b, autobalance: false)
        tab.split(b.id, toward: .right, adding: c, autobalance: false)
        let result = preview(tab, at: CGPoint(x: 5, y: 400), autobalance: autobalance)
        #expect(result.target == .pane(b.id, .edge(.left)))
        var dropped = tab
        dropped.move(a.id, onto: b.id, zone: .edge(.left), autobalance: autobalance)
        let final = dropped.layout.geometry(in: bounds, gap: PaneTheme.gap)
        #expect(result.geometry.panes[c.id] == final.panes[c.id])
        #expect(result.geometry.panes[b.id] == final.panes[b.id])
        #expect(result.landingFrame == final.panes[a.id])

        let newTab = preview(tab, at: CGPoint(x: 600, y: -1), autobalance: autobalance)
        #expect(newTab.target == .newTab)
        #expect(newTab.landingFrame == nil)
        tab.remove(a.id, autobalance: autobalance)
        let remaining = tab.layout.geometry(in: bounds, gap: PaneTheme.gap)
        #expect(newTab.geometry.panes[b.id] == remaining.panes[b.id])
        #expect(newTab.geometry.panes[c.id] == remaining.panes[c.id])
    }
}
