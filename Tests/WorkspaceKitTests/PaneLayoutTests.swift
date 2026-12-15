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
