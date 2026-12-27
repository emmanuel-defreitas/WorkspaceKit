//
//  Extension+Icon.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import WorkspaceUI
import SFSymbols

/// Workspace icon names, drawn as SF Symbols.
@available(macOS 11.0, *)
nonisolated public extension Icon {
    /// The `.plus` symbol used for add.
    static let add = Icon.symbol(.plus)
    /// The `.xmark` symbol used for close.
    static let close = Icon.symbol(.xmark)
    /// The `.chevronDown` symbol used for collapse.
    static let collapse = Icon.symbol(.chevronDown)
    /// The `.chevronRight` symbol used for expand.
    static let expand = Icon.symbol(.chevronRight)
    /// The `.listBulletRectangle` symbol used for tree.
    static let tree = Icon.symbol(.listBulletRectangle)
    /// The `.rectangle` symbol used for pane.
    static let pane = Icon.symbol(.rectangle)
    /// The `.line3Horizontal` symbol used for pane drag.
    static let paneDrag = Icon.symbol(.line3Horizontal)
    /// The `.insetFilledLefthalfRighthalfRectangle` symbol used for split left.
    static let splitLeft = Icon.symbol(.insetFilledLefthalfRighthalfRectangle)
    /// The `.insetFilledRighthalfLefthalfRectangle` symbol used for split right.
    static let splitRight = Icon.symbol(.insetFilledRighthalfLefthalfRectangle)
    /// The `.insetFilledTophalfBottomhalfRectangle` symbol used for split up.
    static let splitUp = Icon.symbol(.insetFilledTophalfBottomhalfRectangle)
    /// The `.insetFilledBottomhalfTophalfRectangle` symbol used for split down.
    static let splitDown = Icon.symbol(.insetFilledBottomhalfTophalfRectangle)
    /// The `.rectangleSplit2x1` symbol used for split columns.
    static let splitColumns = Icon.symbol(.rectangleSplit2x1)
    /// The `.rectangleSplit1x2` symbol used for split rows.
    static let splitRows = Icon.symbol(.rectangleSplit1x2)
    /// The `.arrowLeft` symbol used for focus left.
    static let focusLeft = Icon.symbol(.arrowLeft)
    /// The `.arrowRight` symbol used for focus right.
    static let focusRight = Icon.symbol(.arrowRight)
    /// The `.arrowUp` symbol used for focus up.
    static let focusUp = Icon.symbol(.arrowUp)
    /// The `.arrowDown` symbol used for focus down.
    static let focusDown = Icon.symbol(.arrowDown)
    /// The `.arrowUpLeftAndArrowDownRight` symbol used for zoom pane.
    static let zoomPane = Icon.symbol(.arrowUpLeftAndArrowDownRight)
    /// The `.arrowDownRightAndArrowUpLeft` symbol used for restore layout.
    static let restoreLayout = Icon.symbol(.arrowDownRightAndArrowUpLeft)
    /// The `.rectangleSplit3x1` symbol used for balance panes.
    static let balancePanes = Icon.symbol(.rectangleSplit3x1)
    /// The `.arrowUpRightSquare` symbol used for move to new tab.
    static let moveToNewTab = Icon.symbol(.arrowUpRightSquare)
    /// The `.arrowRightSquare` symbol used for next pane.
    static let nextPane = Icon.symbol(.arrowRightSquare)
    /// The `.arrowLeftSquare` symbol used for previous pane.
    static let previousPane = Icon.symbol(.arrowLeftSquare)
    /// The `.wandAndSparkles` symbol used for animation style.
    static let animationStyle = Icon.symbol(.wandAndSparkles)
    /// The window symbol used for pane headers: `.interfaceWindow` on OS 27 and later,
    /// and its earlier name `.macwindow` before that.
    static let paneHeaders: Icon = {
        if #available(macOS 27.0, iOS 27.0, *) {
            Icon.symbol(.interfaceWindow)
        } else {
            // By name: the catalog's `.macwindow` member is deprecated in
            // favor of the OS 27 name, which these releases don't have.
            Icon.symbol(named: "macwindow")
        }
    }()
    /// The `.circleLefthalfFilled` symbol used for fade inactive panes.
    static let fadeInactivePanes = Icon.symbol(.circleLefthalfFilled)
    /// The `.equalCircle` symbol used for autobalance splits.
    static let autobalanceSplits = Icon.symbol(.equalCircle)
    /// The `.pointerArrowRays` symbol used for focus follows pointer.
    static let focusFollowsPointer = Icon.symbol(.pointerArrowRays)
    /// The `.squareOnSquare` symbol used for tab.
    static let tab = Icon.symbol(.squareOnSquare)
    /// The `.plusSquareOnSquare` symbol used for new tab.
    static let newTab = Icon.symbol(.plusSquareOnSquare)
    /// The `.pencil` symbol used for rename tab.
    static let renameTab = Icon.symbol(.pencil)
    /// The `.xmarkSquare` symbol used for close other tabs.
    static let closeOtherTabs = Icon.symbol(.xmarkSquare)
    /// The `.arrowRightToLine` symbol used for next tab.
    static let nextTab = Icon.symbol(.arrowRightToLine)
    /// The `.arrowLeftToLine` symbol used for previous tab.
    static let previousTab = Icon.symbol(.arrowLeftToLine)
    /// The `.pin` symbol used for pinned.
    static let pinned = Icon.symbol(.pin)
    /// The `.pin` symbol used for pin tab.
    static let pinTab = Icon.symbol(.pin)
    /// The `.pinSlash` symbol used for unpin tab.
    static let unpinTab = Icon.symbol(.pinSlash)
    /// The `.rectangleStack` symbol used for workspace.
    static let workspace = Icon.symbol(.rectangleStack)
    /// The `.rectangleStackBadgePlus` symbol used for new workspace.
    static let newWorkspace = Icon.symbol(.rectangleStackBadgePlus)
    /// The `.arrowshapeTurnUpRight` symbol used for move to workspace.
    static let moveToWorkspace = Icon.symbol(.arrowshapeTurnUpRight)
    /// The window-on-rectangle symbol used for workspace tabs: `.interfaceWindowOnRectangle`
    /// on OS 27 and later, and its earlier name `.macwindowOnRectangle` before that.
    static let workspaceTabs: Icon = {
        if #available(macOS 27.0, iOS 27.0, *) {
            Icon.symbol(.interfaceWindowOnRectangle)
        } else {
            // By name: the catalog's `.macwindowOnRectangle` member is
            // deprecated in favor of the OS 27 name.
            Icon.symbol(named: "macwindow.on.rectangle")
        }
    }()
    /// The `.sidebarLeading` symbol used for sidebar toggle.
    static let sidebarToggle = Icon.symbol(.sidebarLeading)
    /// The SF Symbol name for system controls such as menus.
    var symbol: String { name }
}
