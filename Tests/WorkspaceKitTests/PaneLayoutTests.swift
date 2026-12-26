//
//  PaneLayoutTests.swift
//  Corpora
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import CoreGraphics
import Foundation
import Testing
@testable import WorkspaceCore
@testable import WorkspaceKit

/// The rules a ``PaneLayout`` keeps as panes are split, closed, moved and resized.
@Suite struct PaneLayoutTests {

    @Test func liftingClosesTheGapAndCancellationRestoresTheSplit() throws {
        let bounds = CGRect(x: 0, y: 0, width: 1008, height: 400)
        let layout = pair.settingRatio(0.3, ofSplit: splitID)
        let original = layout.geometry(in: bounds, gap: 8)
        let drag = PaneDrag(
            paneID: b,
            startLocation: CGPoint(x: 400, y: 20),
            location: CGPoint(x: 250, y: 120)
        )
        let lifted = layout.geometry(in: bounds, gap: 8, lifting: drag)
        let source = try #require(original.panes[b])
        #expect(lifted.panes[b] == source.offsetBy(dx: -150, dy: 100))
        #expect(lifted.panes[a] == bounds)
        #expect(lifted.splits.isEmpty)
        #expect(layout.geometry(in: bounds, gap: 8, lifting: nil) == original)
    }

    private let a = UUID()
    private let b = UUID()
    private let c = UUID()
    private let splitID = UUID()

    /// `a` and `b` side by side.
    private var pair: PaneLayout {
        PaneLayout.pane(a).splitting(a, with: b, on: .right, splitID: splitID)
    }

    @Test func minimizingPreservesTheDocumentAndDividerAcrossSaveAndRestore() throws {
        var tab = WorkspaceTab(pane: Pane(id: a, title: "Notes"))
        tab.split(a, toward: .right, adding: Pane(id: b, title: "Photo"), autobalance: false)
        let bounds = CGRect(x: 0, y: 0, width: 900, height: 600)
        let divider = try #require(tab.layout.geometry(in: bounds, gap: 8).splits.first)
        tab.setRatio(0.32, ofSplit: divider.id)
        let original = tab
        tab.toggleZoom(b)
        tab.minimize(b)
        tab.focus(b) // A simultaneous click on the header can arrive after the button.
        #expect(tab.focusedPaneID == a)
        #expect(tab.zoomedPaneID == nil)
        #expect(tab.visibleLayout.geometry(in: bounds, gap: 8).panes == [a: bounds])
        #expect(tab.orderedPanes == original.orderedPanes)
        #expect(!tab.canZoom && !tab.canMovePanes && !tab.canMinimize)

        var saved = try JSONDecoder().decode(WorkspaceTab.self, from: JSONEncoder().encode(tab))
        #expect(saved == tab)
        saved.show(b)
        #expect(saved == original)
    }

    @Test func focusSkipsMinimizedPanesAndClosingTheLastVisibleOneRestoresANeighbor() {
        var tab = WorkspaceTab(pane: Pane(id: a, title: "A"))
        tab.split(a, toward: .right, adding: Pane(id: b, title: "B"), autobalance: false)
        tab.split(b, toward: .right, adding: Pane(id: c, title: "C"), autobalance: false)
        tab.minimize(b)
        tab.moveFocus(toward: .left, wraps: false)
        #expect(tab.focusedPaneID == a)
        tab.focusAdjacentPane(step: 1)
        #expect(tab.focusedPaneID == c)
        tab.minimize(c)
        tab.minimize(a)
        #expect(tab.minimizedPaneIDs == [b, c])
        tab.remove(a, autobalance: true)
        #expect(tab.focusedPaneID == b)
        #expect(tab.visibleLayout == .pane(b))
        tab.remove(c, autobalance: true)
        #expect(tab.minimizedPaneIDs.isEmpty)
        #expect(tab.layout == .pane(b))
    }

    // MARK: - Splitting

    @Test func splittingPutsTheNewPaneOnTheSideAskedFor() {
        #expect(pair.paneIDs == [a, b])
        #expect(PaneLayout.pane(a).splitting(a, with: b, on: .left, splitID: splitID).paneIDs == [b, a])
        #expect(PaneLayout.pane(a).splitting(a, with: b, on: .top, splitID: splitID).paneIDs == [b, a])
    }

    @Test func aNewSplitIsHalfAndHalfAlongTheSidesAxis() throws {
        guard case let .split(split) = pair else {
            Issue.record("Splitting a pane makes a split")
            return
        }
        #expect(split.id == splitID)
        #expect(split.axis == .horizontal)
        #expect(split.ratio == 0.5)
        #expect(!split.isPinned)
    }

    @Test func splittingAPaneThatIsNotThereChangesNothing() {
        #expect(pair.splitting(c, with: UUID(), on: .right, splitID: UUID()) == pair)
    }

    // MARK: - Removing

    @Test func removingAPaneGivesItsSiblingTheWholeArea() {
        #expect(pair.removing(a) == .pane(b))
        #expect(pair.removing(b) == .pane(a))
    }

    @Test func removingTheLastPaneLeavesNoLayout() {
        #expect(PaneLayout.pane(a).removing(a) == nil)
    }

    // MARK: - Swapping

    @Test func swappingTradesPlacesAndKeepsTheSplit() {
        let swapped = pair.swapping(a, b)
        #expect(swapped.paneIDs == [b, a])
        #expect(swapped.swapping(a, b) == pair)
    }

    // MARK: - Ratios

    @Test func settingARatioPinsTheSplit() {
        guard case let .split(split) = pair.settingRatio(0.3, ofSplit: splitID) else {
            Issue.record("Setting a ratio keeps the split")
            return
        }
        #expect(split.ratio == 0.3)
        #expect(split.isPinned)
    }

    @Test func threePanesInARowEachGetAThird() {
        let row = pair.splitting(b, with: c, on: .right, splitID: UUID()).equalized()
        let frames = row.unitFrames()
        for id in [a, b, c] {
            #expect(abs((frames[id]?.width ?? 0) - 1.0 / 3.0) < 0.0001)
        }
    }

    @Test func equalizingLeavesAPinnedSplitUnlessTold() {
        let pinned = pair.settingRatio(0.3, ofSplit: splitID)
        #expect(pinned.equalized() == pinned)
        #expect(pinned.equalized(keepingPinned: false) == pair)
    }

    // MARK: - Measuring

    @Test func panesAddUpAlongTheirAxisOnly() {
        #expect(pair.spanCount(along: .horizontal) == 2)
        #expect(pair.spanCount(along: .vertical) == 1)
        #expect(pair.minimumLength(along: .horizontal, paneMinimum: 100, gap: 8) == 208)
    }

    @Test func theGapIsTakenOutBeforeTheAreaIsShared() {
        let geometry = pair.geometry(in: CGRect(x: 0, y: 0, width: 208, height: 100), gap: 8)
        #expect(geometry.panes[a] == CGRect(x: 0, y: 0, width: 100, height: 100))
        #expect(geometry.panes[b] == CGRect(x: 108, y: 0, width: 100, height: 100))
    }

    @Test func aNeighbourIsFoundAcrossTheSplit() {
        #expect(pair.neighbour(of: a, toward: .right, wraps: false) == b)
        #expect(pair.neighbour(of: a, toward: .left, wraps: false) == nil)
        #expect(pair.neighbour(of: a, toward: .left, wraps: true) == b)
    }
}

// MARK: - Locations and regions

@Suite struct PaneLocationTests {

    private let a = UUID()
    private let b = UUID()
    private let c = UUID()
    private let d = UUID()

    private var quad: PaneLayout {
        // a top leading, b top trailing, c bottom leading, d bottom trailing.
        let row = PaneLayout.pane(a).splitting(a, with: b, on: .right, splitID: UUID())
        let down = row.splitting(a, with: c, on: .bottom, splitID: UUID())
        return down.splitting(b, with: d, on: .bottom, splitID: UUID())
    }

    private var pair: PaneLayout {
        PaneLayout.pane(a).splitting(a, with: b, on: .right, splitID: UUID())
    }

    @Test func aPaneReportsItsCenterAndCorners() throws {
        let geometry = quad.geometry(in: CGRect(x: 0, y: 0, width: 208, height: 208), gap: 8)
        let aLocation = try #require(geometry.location(of: a))
        #expect(aLocation.center == CGPoint(x: 50, y: 50))
        #expect(aLocation.corners.topLeading)
        #expect(!aLocation.corners.topTrailing)
        #expect(!aLocation.corners.bottomLeading)

        let dLocation = geometry.location(of: d)
        #expect(dLocation?.center == CGPoint(x: 158, y: 158))
        #expect(dLocation?.corners.bottomTrailing == true)
        #expect(dLocation?.corners.bottomLeading == false)
        #expect(dLocation?.corners.topTrailing == false)

        let bLocation = geometry.location(of: b)
        #expect(bLocation?.center == CGPoint(x: 158, y: 50))
        #expect(bLocation?.corners.topTrailing == true)
        #expect(bLocation?.corners.topLeading == false)
    }

    @Test func aGeometryBoundsAreEveryPaneFrameAndTheGaps() {
        let geometry = pair.geometry(in: CGRect(x: 0, y: 0, width: 208, height: 100), gap: 8)
        #expect(geometry.bounds == CGRect(x: 0, y: 0, width: 208, height: 100))
        #expect(geometry.location(of: UUID()) == nil)
    }
}

@Suite struct WorkspacePaneRegionTests {

    @Test func aWorkspaceListsItsTopLeadingPanesFromNearestToFarthest() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let preferences = WorkspacePreferences(storage: storage)
        preferences.$motion.set(.off)
        let controller = WorkspaceController(preferences: preferences, storage: storage)
        controller.splitPane(toward: .right)

        let region = try #require(controller.workspace.topLeadingPanes().first)
        #expect(region.region.frame.minX == 0)
        #expect(region.region.frame.minY == 0)
        #expect(region.region.frame.width == 0.5)
    }
}

extension WorkspacePaneRegionTests {

    @Test func theNearestTopLeadingPaneComesFirstAcrossTabs() throws {
        let suite = "WorkspaceKitTests.\(UUID())"
        let storage = try #require(UserDefaults(suiteName: suite))
        defer { storage.removePersistentDomain(forName: suite) }
        let preferences = WorkspacePreferences(storage: storage)
        preferences.$motion.set(.off)
        let controller = WorkspaceController(preferences: preferences, storage: storage)
        let tabID = try #require(controller.selectedTab?.id)

        controller.splitPane(toward: .right)
        let first = try #require(controller.workspace.tabs.first { $0.id == tabID }?.orderedPanes.first?.id)
        controller.splitPane(first, toward: .bottom)
        let topLeft = try #require(controller.workspace.tabs.first { $0.id == tabID }?.layout.paneIDs.first)
        controller.splitPane(topLeft, toward: .right)

        let topLeading = controller.workspace.topLeadingPanes()
        #expect(topLeading.count == 2)
        #expect(topLeading.first?.region.frame.minX == 0)
        #expect(topLeading.allSatisfy { $0.region.frame.minY == 0 })
        #expect(topLeading[0].region.frame.minX < topLeading[1].region.frame.minX)
    }
}
