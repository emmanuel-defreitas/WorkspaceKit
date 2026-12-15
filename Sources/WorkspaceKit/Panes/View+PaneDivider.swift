//
//  View+PaneDivider.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import WorkspaceCore
import SwiftUI

/// The draggable area in the gap between two panes.
///
/// - Dragging it resizes the two sides. Neither gets smaller than `PaneTheme.minimumSize`.
/// - Double-clicking it shares that split's area evenly again.
/// - It's invisible at rest, as Rex's comfortable panes have no divider line, and shows a
///   thin accent line while hovered or dragged.
///
/// The drag reports a ratio on every move and commits once at the end, so the layout is
/// saved once per drag and not once per mouse event.
struct PaneDividerView: View {
    let placement: PaneSplitPlacement
    /// The ratio the split should show while the drag goes on.
    let onDrag: (CGFloat) -> Void
    /// The drag is over; the last ratio reported is the one to keep.
    let onDragEnded: () -> Void
    /// A double-click: share the split's area evenly.
    let onBalance: () -> Void

    @State private var isHovered = false
    /// The first side's length when the drag began; drags move it by their translation.
    @State private var dragStartLength: CGFloat?

    private var split: PaneSplit { placement.split }
    private var isHorizontal: Bool { split.axis == .horizontal }

    var body: some View {
        let isActive = isHovered || dragStartLength != nil
        let frame = hitFrame

        Capsule()
            .fill(PaneTheme.dividerHighlight)
            .frame(width: isHorizontal ? 2 : nil, height: isHorizontal ? nil : 2)
            .padding(isHorizontal ? .vertical : .horizontal, PaneTheme.cornerRadius)
            .opacity(isActive ? 1 : 0)
            .animation(PaneTheme.hoverAnimation, value: isActive)
            .frame(width: frame.width, height: frame.height)
            .contentShape(.rect)
            .pointerStyle(isHorizontal ? .columnResize : .rowResize)
            .onHover { isHovered = $0 }
            .gesture(resizeGesture)
            .onTapGesture(count: 2, perform: onBalance)
            .accessibilityElement()
        .accessibilityIdentifier("workspace.divider.\(split.id)")
            .accessibilityLabel(isHorizontal ? "Vertical divider" : "Horizontal divider")
            .accessibilityValue(Text(split.ratio, format: .percent.precision(.fractionLength(0))))
            .accessibilityAdjustableAction { direction in
                let step = placement.available * 0.05
                let length = placement.firstLength + (direction == .increment ? step : -step)
                onDrag(ratio(forFirstLength: length))
                onDragEnded()
            }
            .offset(x: frame.minX, y: frame.minY)
    }

    /// Global space, because the handle itself moves while it's dragged.
    private var resizeGesture: some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .global)
            .onChanged { value in
                let start = dragStartLength ?? placement.firstLength
                if dragStartLength == nil { dragStartLength = start }
                let translation = isHorizontal ? value.translation.width : value.translation.height
                onDrag(ratio(forFirstLength: start + translation))
            }
            .onEnded { _ in
                dragStartLength = nil
                onDragEnded()
            }
    }

    /// The handle's hit area, centred in the gap between the split's two sides.
    private var hitFrame: CGRect {
        let rect = placement.rect
        let thickness = PaneTheme.dividerHitThickness
        let offset = placement.firstLength + (PaneTheme.gap - thickness) / 2
        return isHorizontal
            ? CGRect(x: rect.minX + offset, y: rect.minY, width: thickness, height: rect.height)
            : CGRect(x: rect.minX, y: rect.minY + offset, width: rect.width, height: thickness)
    }

    /// The ratio for a first-side length, kept where both sides still fit their panes.
    private func ratio(forFirstLength length: CGFloat) -> CGFloat {
        let available = placement.available
        guard available > 0 else { return split.ratio }
        let paneMinimum = isHorizontal ? PaneTheme.minimumSize.width : PaneTheme.minimumSize.height
        let firstMinimum = split.first.minimumLength(along: split.axis, paneMinimum: paneMinimum, gap: PaneTheme.gap)
        let secondMinimum = split.second.minimumLength(along: split.axis, paneMinimum: paneMinimum, gap: PaneTheme.gap)
        // When the split is too small for both minimums, share what's there in proportion.
        guard firstMinimum + secondMinimum <= available else {
            return firstMinimum / (firstMinimum + secondMinimum)
        }
        return min(max(length, firstMinimum), available - secondMinimum) / available
    }
}
