//
//  Pane+Popover.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/19/26.
//

import SwiftUI
import AppKit

/// Presents split choices, arrangement tiles, zoom and optional host commands.
public struct PanePopover: View {

    private let splits: [PaneSplitOption]
        /// What the popover's Arrange row offers, in order. Empty hides the row.
    private let arrangeOptions: [PaneSplitOption]
        /// Any custom options the app adds below Expand, in order. Empty hides them.
    private let slots: [PaneWindowControlsSlot]
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
        //
    @Environment(\.isZoomed) private var isZoomed: Bool
    @Environment(\.canZoom) private var canZoom: Bool
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.popoverColorScheme) private var popoverColorScheme
    private var showsSplits: Bool { !isZoomed && !splits.isEmpty }
    private var showsArrangeRow: Bool { !isZoomed && !arrangeOptions.isEmpty }

    private var onSplitChange: (PaneSplitOption) -> Void
    private var onArrangeChange: ((PaneSplitOption) -> Void)?
    private var onZoom: () -> Void

    /// Creates a popover with split and arrangement choices plus extra commands.
    public init(
        splits: [PaneSplitOption],
        arrangeOptions: [PaneSplitOption],
        slots: [PaneWindowControlsSlot],
        onSplit: @escaping (PaneSplitOption) -> Void,
        onArrange: @escaping (PaneSplitOption) -> Void,
        onZoom: @escaping () -> Void
    ) {
        self.splits = splits
        self.arrangeOptions = arrangeOptions
        self.slots = slots
        self.onSplitChange = onSplit
        self.onArrangeChange = onArrange
        self.onZoom = onZoom
    }

    /// Presents split and arrangement choices without extra command slots.
    public init(
        splits: [PaneSplitOption],
        arrangeOptions: [PaneSplitOption],
        onSplit: @escaping (PaneSplitOption) -> Void,
        onArrange: @escaping (PaneSplitOption) -> Void,
        onZoom: @escaping () -> Void
    ) {
        self.splits = splits
        self.arrangeOptions = arrangeOptions
        self.slots = []
        self.onSplitChange = onSplit
        self.onArrangeChange = onArrange
        self.onZoom = onZoom
    }

    /// Presents self-contained options and slots with a separate zoom handler.
    public init(
        splits: [PaneSplitOption],
        slots: [PaneWindowControlsSlot],
        arrangeOptions: [PaneSplitOption],
        onZoom: @escaping () -> Void
    ) {
        self.splits = splits
        self.arrangeOptions = arrangeOptions
        self.slots = slots
        self.onSplitChange = { _ in  }
        self.onArrangeChange = nil
        self.onZoom = onZoom
    }

    /// Presents split choices and extra commands without an arrangement grid.
    public init(
        splits: [PaneSplitOption],
        slots: [PaneWindowControlsSlot],
        onSplit: @escaping (PaneSplitOption) -> Void,
        onZoom: @escaping () -> Void
    ) {
        self.splits = splits
        self.arrangeOptions = []
        self.slots = slots
        self.onSplitChange = onSplit
        self.onArrangeChange = nil
        self.onZoom = onZoom
    }

    /// Presents only split choices and the zoom command.
    public init(
        splits: [PaneSplitOption],
        onSplit: @escaping (PaneSplitOption) -> Void,
        onZoom: @escaping () -> Void
    ) {
        self.splits = splits
        self.arrangeOptions = []
        self.slots = []
        self.onSplitChange = onSplit
        self.onArrangeChange = nil
        self.onZoom = onZoom
    }

    public var body: some View {
        VStack {
            if showsSplits {
                GroupBox {
                    splitRow
                } label: {
                    sectionLabel("Split")
                }
            }

            if showsArrangeRow {
                GroupBox {
                    arrangeRow
                } label: {
                    sectionLabel("Arrange")
                }
            }

            expandItem(isZoomed ? "Shrink" : "Expand")

            ForEach(slots) { slot in

                slotItem(slot)
            }

        }
        .padding(.horizontal, 10)
        .padding(.vertical,10)
        .environment(\.colorScheme, popoverColorScheme ?? colorScheme)
    }


        /// A row of split tiles, in the pattern of the window controls' zoom menu.
    private var splitRow: some View {
        HStack {
            ForEach(splits) { option in
                optionTile(option)
            }
        }
    }

        /// The consumer's arrange tiles. Empty state is left to it, if it asks for one.
    private var arrangeRow: some View {
        LazyVGrid(columns: columns, spacing: PaneControlTheme.popoverTileSpacing) {
            ForEach(arrangeOptions, id: \.self.id) { option in
                optionTile(option)
            }
        }
    }

        /// One tile of a row. It closes the popover once chosen.
    private func optionTile(_ option: PaneSplitOption) -> some View {
        Button {
            option.action()
        } label: {
            Image(systemName: option.icon.name)
                .imageScale(.large)
                .font(.title3)
                .padding(.vertical, 6)
        }
        .buttonSizing(.flexible)
        .buttonStyle(.accessoryBar)
        .buttonBorderShape(.buttonBorder)
        .disabled(!option.isEnabled)
        .opacity(option.isEnabled ? 1 : 0.35)
        .linkPointer()
        .help(option.label)
    }

        /// The Expand item: arrows pointing out while the pane isn't zoomed, in while it is.
    private func expandItem(_ title: LocalizedStringKey) -> some View {
        Button {
            if canZoom {
                onZoom()
            }
        } label: {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: zoomGlyph.name)
            }
            .fontWeight(.semibold)
            .foregroundStyle(.primary)
        }
        .buttonStyle(.accessoryBar)
        .buttonSizing(.flexible)
        .controlSize(.large)
        .disabled(!canZoom)
        .opacity(canZoom ? 1 : 0.35)
        .linkPointer()
        .accessibilityLabel(Text(title))
    }

    private var zoomGlyph: Icon {
        isZoomed
        ? Icon.symbol(.arrowDownRightAndArrowUpLeft)
        : Icon.symbol(.arrowUpLeftAndArrowDownRight)
    }

    private func slotItem(_ slot: PaneWindowControlsSlot) -> some View {
        Button {
            slot.action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: slot.icon.name)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.primary)
                Text(slot.title)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(.primary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!slot.isEnabled)
        .opacity(slot.isEnabled ? 1 : 0.35)
        .linkPointer()
        .help(slot.title)
        .accessibilityLabel(Text(slot.title))
    }

    private func sectionLabel(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.caption)
            .foregroundStyle(.secondary)
    }

}

#Preview(traits: .fixedLayout(width: 150, height: 400)) {
        // WorkspaceUI can't import WorkspaceCore (Core depends on UI), so the
        // preview builds its options from WorkspaceUI types only.
    let splits = [
        PaneSplitOption(icon: .symbol(.insetFilledRighthalfRectangle), label: "Split Right") {},
        PaneSplitOption(icon: .symbol(.insetFilledBottomhalfRectangle), label: "Split Down") {},
    ]

    let options: [PaneSplitOption] = [
        .init(icon: .symbol(.insetFilledRighthalfRectangle), label: "Move down") {},
        .init(icon: .symbol(.insetFilledRighthalfRectangle), label: "Move down") {},
            .init(icon: .symbol(.insetFilledRighthalfRectangle), label: "Move down") {}
    ]

    VStack {
        PanePopover(
            splits: splits,
            arrangeOptions: options
        ) { _ in
            //
        } onArrange: { _ in
            //
        } onZoom: {
            //
        }

    }
    .environment(\.canZoom, true)
    .presentedWindowStyle(.plain)
    .background(.clear)
    .containerBackground(.clear, for: .window)


}

extension PanePopover {

    @Observable
    class ViewModel {

    }

}
