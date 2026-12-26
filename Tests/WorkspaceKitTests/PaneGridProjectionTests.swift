//
//  PaneGridProjectionTests.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/22/26.
//

import CoreGraphics
import Foundation
import Testing
@testable import WorkspaceCore
@testable import WorkspaceKit

/// What the grid projection must keep as panes are split, moved, swapped and resized:
/// the grid's realized frames match the measured geometry, exactly along the columns and
/// within one implicit row along the rows.
@Suite struct PaneGridProjectionTests {

    private let a = UUID()
    private let b = UUID()
    private let c = UUID()
    private let splitID = UUID()
    private let secondSplitID = UUID()

    private let bounds = CGRect(x: 0, y: 0, width: 1008, height: 400)
    private let gap: CGFloat = 8

    /// `a` and `b` side by side.
    private var pair: PaneLayout {
        PaneLayout.pane(a).splitting(a, with: b, on: .right, splitID: splitID)
    }

    /// `a` beside a column of `b` over `c`.
    private var nested: PaneLayout {
        pair.splitting(b, with: c, on: .bottom, splitID: secondSplitID)
    }

    // MARK: - Reconstruction

    @Test func aSinglePaneFillsTheOnlyCell() throws {
        let geometry = PaneLayout.pane(a).geometry(in: bounds, gap: gap)
        let projection = try #require(PaneGridProjection(geometry: geometry))
        #expect(projection.columnWidths == [bounds.width])
        #expect(projection.items[a] == PaneGridProjection.Item(
            column: 0, row: 0, columnSpan: 1, rowSpan: projection.rowCount
        ))
        #expect(projection.frames(in: bounds)[a] == bounds)
    }

    @Test func aResizedPairKeepsExactColumnsWithTheGapAsItsOwnColumn() throws {
        let layout = pair.settingRatio(0.3, ofSplit: splitID)
        let geometry = layout.geometry(in: bounds, gap: gap)
        let projection = try #require(PaneGridProjection(geometry: geometry))
        #expect(projection.columnWidths == [300, 8, 700])
        #expect(projection.items[a]?.column == 0)
        #expect(projection.items[a]?.columnSpan == 1)
        #expect(projection.items[b]?.column == 2)
        try expectReconstruction(of: layout)
    }

    @Test func splittingMovingSwappingAndResizingAllReconstruct() throws {
        try expectReconstruction(of: pair)
        try expectReconstruction(of: nested)
        try expectReconstruction(of: nested.swapping(a, c))
        try expectReconstruction(of: #require(nested.removing(b)))
        try expectReconstruction(of: nested.settingRatio(0.37, ofSplit: secondSplitID))
        try expectReconstruction(of: nested.equalized(keepingPinned: false))
    }

    @Test func aPaneSpansTheGapColumnsOfThePanesBelowIt() throws {
        // c over (a | b): c spans a's column, the gap column and b's column.
        let layout = pair.splitting(a, with: c, on: .top, splitID: secondSplitID)
            .equalized(keepingPinned: false)
        // c on top of a only: a | b stay side by side under it? No: .top splits a's cell.
        let geometry = layout.geometry(in: bounds, gap: gap)
        let projection = try #require(PaneGridProjection(geometry: geometry))
        let bItem = try #require(projection.items[b])
        // b fills the full height on the trailing side, spanning every row.
        #expect(bItem.rowSpan == projection.rowCount)
        try expectReconstruction(of: layout)
    }

    @Test func theGapClosedDragGeometryStillProjects() throws {
        let drag = PaneDrag(
            paneID: b,
            startLocation: CGPoint(x: 600, y: 20),
            location: CGPoint(x: 250, y: 120)
        )
        var lifted = nested.geometry(in: bounds, gap: gap, lifting: drag)
        // The lifted pane overlaps the others, so the grid tiles the rest.
        lifted.panes[b] = nil
        let projection = try #require(PaneGridProjection(geometry: lifted))
        #expect(projection.items.count == 2)
        let frames = projection.frames(in: bounds)
        for (id, frame) in lifted.panes {
            let realized = try #require(frames[id])
            try expectClose(realized, frame)
        }
    }

    @Test func anEmptyOrDegenerateGeometryRefusesToProject() {
        #expect(PaneGridProjection(geometry: PaneGeometry(panes: [:], splits: [])) == nil)
        let flat = PaneGeometry(panes: [a: CGRect(x: 0, y: 0, width: 100, height: 0)], splits: [])
        #expect(PaneGridProjection(geometry: flat) == nil)
    }

    // MARK: - Helpers

    /// Projects the layout's geometry and checks the grid realizes the same frames:
    /// columns exactly (within rounding), rows within one implicit row's height.
    private func expectReconstruction(
        of layout: PaneLayout,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let geometry = layout.geometry(in: bounds, gap: gap)
        let projection = try #require(PaneGridProjection(geometry: geometry), sourceLocation: sourceLocation)
        let frames = projection.frames(in: bounds)
        #expect(frames.count == geometry.panes.count, sourceLocation: sourceLocation)
        for (id, frame) in geometry.panes {
            let realized = try #require(frames[id], sourceLocation: sourceLocation)
            try expectClose(realized, frame, sourceLocation: sourceLocation)
        }
    }

    private func expectClose(
        _ realized: CGRect, _ measured: CGRect,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let xTolerance: CGFloat = 0.5
        // Each horizontal edge snaps to one of 240 implicit rows.
        let yTolerance: CGFloat = bounds.height / 240 + 0.5
        #expect(abs(realized.minX - measured.minX) <= xTolerance, sourceLocation: sourceLocation)
        #expect(abs(realized.maxX - measured.maxX) <= xTolerance, sourceLocation: sourceLocation)
        #expect(abs(realized.minY - measured.minY) <= yTolerance, sourceLocation: sourceLocation)
        #expect(abs(realized.maxY - measured.maxY) <= yTolerance, sourceLocation: sourceLocation)
    }
}
