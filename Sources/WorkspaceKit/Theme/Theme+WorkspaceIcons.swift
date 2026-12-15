//
//  Theme+WorkspaceIcons.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import CorporaUI
import SwiftUI
import WorkspaceCore

/// Maps workspace artwork to host icons. Defaults to SF Symbols, requiring no image assets.
public struct WorkspaceIcons {
    private var replacements: [Icon: Icon]

    /// Replaces selected icons while retaining all others.
    public init(replacements: [Icon: Icon]) { self.replacements = replacements }

    /// Preserves the original Jiggicons; the host must register its licensed drawings.
    public static let original = WorkspaceIcons(replacements: [:])

    /// System equivalents of the workspace's named drawings.
    public static let system = WorkspaceIcons(replacements: [
        .add: .symbol(.plus),
        .close: .symbol(.xmark),
        .collapse: .symbol(.chevronDown),
        .expand: .symbol(.chevronRight),
        .tree: .symbol(.listBulletRectangle),
        .pane: .symbol(.rectangle),
        .paneDrag: .symbol(.line3Horizontal),
        .splitLeft: .symbol(.insetFilledLefthalfRectangle),
        .splitRight: .symbol(.insetFilledRighthalfRectangle),
        .splitUp: .symbol(.insetFilledTophalfRectangle),
        .splitDown: .symbol(.insetFilledBottomhalfRectangle),
        .splitColumns: .symbol(.rectangleSplit2x1),
        .splitRows: .symbol(.rectangleSplit1x2),
        .focusLeft: .symbol(.arrowLeft),
        .focusRight: .symbol(.arrowRight),
        .focusUp: .symbol(.arrowUp),
        .focusDown: .symbol(.arrowDown),
        .zoomPane: .symbol(.arrowUpLeftAndArrowDownRight),
        .restoreLayout: .symbol(.arrowDownRightAndArrowUpLeft),
        .balancePanes: .symbol(.rectangleSplit3x1),
        .moveToNewTab: .symbol(.arrowUpRightSquare),
        .nextPane: .symbol(.arrowRightSquare),
        .previousPane: .symbol(.arrowLeftSquare),
        .animationStyle: .symbol(.wandAndSparkles),
        .paneHeaders: .symbol(.macwindow),
        .fadeInactivePanes: .symbol(.circleLefthalfFilled),
        .autobalanceSplits: .symbol(.equalCircle),
        .focusFollowsPointer: .symbol(.pointerArrowRays),
        .tab: .symbol(.squareOnSquare),
        .newTab: .symbol(.plusSquareOnSquare),
        .renameTab: .symbol(.pencil),
        .closeOtherTabs: .symbol(.xmarkSquare),
        .nextTab: .symbol(.arrowRightToLine),
        .previousTab: .symbol(.arrowLeftToLine),
        .pinned: .symbol(.pin),
        .pinTab: .symbol(.pin),
        .unpinTab: .symbol(.pinSlash),
        .workspace: .symbol(.rectangleStack),
        .newWorkspace: .symbol(.rectangleStackBadgePlus),
        .moveToWorkspace: .symbol(.arrowshapeTurnUpRight),
        .workspaceTabs: .symbol(.macwindowOnRectangle),
    ])

    /// Resolves an icon without changing the pane's saved representation.
    public func resolve(_ icon: Icon) -> Icon { replacements[icon] ?? icon }
}

/// The icon palette used throughout panes and the sidebar.
public extension EnvironmentValues {
    @Entry var workspaceIcons: WorkspaceIcons = .system
}
