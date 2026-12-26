//
//  Model+PaneGridProjection.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/22/26.
//

import CoreGraphics
import Foundation
import WorkspaceCore

/// Projects a measured ``PaneGeometry`` onto a CSS-style grid: a column template plus a
/// start cell and span for every pane, as the exyte/Grid library consumes them.
///
/// The projection is exact along the columns, because a grid accepts an arbitrary column
/// template (`.fr` per column, with the gaps between panes as columns of their own). It is
/// quantized along the rows, because exyte/Grid takes a track template on one axis only:
/// the rows are implicit, equal-height tracks, so each horizontal edge snaps to the nearest
/// of `rowResolution` grid lines. A pane's vertical position is therefore within
/// `height / rowResolution` of the measured frame, while equal splits land exactly.
nonisolated struct PaneGridProjection: Equatable {
    /// One pane's cell range in the grid.
    struct Item: Equatable {
        /// The leading column the pane starts in.
        var column: Int
        /// The top row the pane starts in.
        var row: Int
        /// How many columns the pane covers, gap columns included.
        var columnSpan: Int
        /// How many implicit rows the pane covers.
        var rowSpan: Int
    }

    /// Every column's width in points, leading to trailing, as measured. Gaps between
    /// side-by-side panes are columns of their own, so panes above them span across.
    var columnWidths: [CGFloat]
    /// How many implicit equal-height rows the grid needs.
    var rowCount: Int
    /// Each pane's cell range.
    var items: [Pane.ID: Item]

    /// Projects the geometry, or `nil` for an empty geometry or one whose frames don't
    /// tile a rectangle (for example, a lifted pane following the pointer).
    init?(geometry: PaneGeometry, rowResolution: Int = 240, tolerance: CGFloat = 0.5) {
        let frames = geometry.panes
        guard !frames.isEmpty, rowResolution > 0 else { return nil }

        let xs = Self.gridLines(frames.values.flatMap { [$0.minX, $0.maxX] }, tolerance: tolerance)
        let ys = Self.gridLines(frames.values.flatMap { [$0.minY, $0.maxY] }, tolerance: tolerance)
        guard xs.count >= 2, ys.count >= 2, let top = ys.first, let bottom = ys.last,
            bottom - top > 0
        else { return nil }

        columnWidths = zip(xs.dropFirst(), xs).map { $0 - $1 }

        // Snap each horizontal edge to a grid line, keeping distinct edges distinct so
        // thin rows (the gap between stacked panes) never collapse to nothing.
        let height = bottom - top
        var rowLines: [Int] = []
        for y in ys {
            var line = Int((CGFloat(rowResolution) * (y - top) / height).rounded())
            if let last = rowLines.last, line <= last { line = last + 1 }
            rowLines.append(line)
        }
        guard let count = rowLines.last, count > 0 else { return nil }
        rowCount = count

        var items: [Pane.ID: Item] = [:]
        for (id, frame) in frames {
            guard let firstColumn = Self.line(at: frame.minX, in: xs, tolerance: tolerance),
                let lastColumn = Self.line(at: frame.maxX, in: xs, tolerance: tolerance),
                let firstRow = Self.line(at: frame.minY, in: ys, tolerance: tolerance),
                let lastRow = Self.line(at: frame.maxY, in: ys, tolerance: tolerance),
                lastColumn > firstColumn, lastRow > firstRow
            else { return nil }
            items[id] = Item(
                column: firstColumn,
                row: rowLines[firstRow],
                columnSpan: lastColumn - firstColumn,
                rowSpan: rowLines[lastRow] - rowLines[firstRow]
            )
        }
        self.items = items
    }

    // MARK: - Reconstruction

    /// The frames the grid will realize in `bounds`: columns proportional to the measured
    /// widths, rows as equal shares. Tests compare these against the source geometry.
    func frames(in bounds: CGRect) -> [Pane.ID: CGRect] {
        let totalWidth = columnWidths.reduce(0, +)
        guard totalWidth > 0, rowCount > 0 else { return [:] }
        let scale = bounds.width / totalWidth
        let rowHeight = bounds.height / CGFloat(rowCount)
        var frames: [Pane.ID: CGRect] = [:]
        for (id, item) in items {
            let x = columnWidths.prefix(item.column).reduce(0, +) * scale
            let width = columnWidths[item.column ..< item.column + item.columnSpan].reduce(0, +) * scale
            frames[id] = CGRect(
                x: bounds.minX + x,
                y: bounds.minY + CGFloat(item.row) * rowHeight,
                width: width,
                height: CGFloat(item.rowSpan) * rowHeight
            )
        }
        return frames
    }

    // MARK: - Grid lines

    /// The distinct values, sorted, with values closer than `tolerance` merged.
    private static func gridLines(_ values: [CGFloat], tolerance: CGFloat) -> [CGFloat] {
        var lines: [CGFloat] = []
        for value in values.sorted() {
            if let last = lines.last, value - last <= tolerance { continue }
            lines.append(value)
        }
        return lines
    }

    /// The index of the grid line at `value`, or `nil` when no line is within `tolerance`.
    private static func line(at value: CGFloat, in lines: [CGFloat], tolerance: CGFloat) -> Int? {
        lines.firstIndex { abs($0 - value) <= tolerance }
    }
}
