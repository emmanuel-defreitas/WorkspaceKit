//
//  Extension+Icon.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import WorkspaceUI
import SFSymbols

/// Workspace icon names, drawn as SF Symbols.
nonisolated public extension Icon {
    static let add = Icon.symbol(.plus)
    static let close = Icon.symbol(.xmark)
    static let collapse = Icon.symbol(.chevronDown)
    static let expand = Icon.symbol(.chevronRight)
    static let tree = Icon.symbol(.listBulletRectangle)
    static let pane = Icon.symbol(.rectangle)
    static let paneDrag = Icon.symbol(.line3Horizontal)
    static let splitLeft = Icon.symbol(.insetFilledLefthalfRighthalfRectangle)
    static let splitRight = Icon.symbol(.insetFilledRighthalfLefthalfRectangle)
    static let splitUp = Icon.symbol(.insetFilledTophalfBottomhalfRectangle)
    static let splitDown = Icon.symbol(.insetFilledBottomhalfTophalfRectangle)
    static let splitColumns = Icon.symbol(.rectangleSplit2x1)
    static let splitRows = Icon.symbol(.rectangleSplit1x2)
    static let focusLeft = Icon.symbol(.arrowLeft)
    static let focusRight = Icon.symbol(.arrowRight)
    static let focusUp = Icon.symbol(.arrowUp)
    static let focusDown = Icon.symbol(.arrowDown)
    static let zoomPane = Icon.symbol(.arrowUpLeftAndArrowDownRight)
    static let restoreLayout = Icon.symbol(.arrowDownRightAndArrowUpLeft)
    static let balancePanes = Icon.symbol(.rectangleSplit3x1)
    static let moveToNewTab = Icon.symbol(.arrowUpRightSquare)
    static let nextPane = Icon.symbol(.arrowRightSquare)
    static let previousPane = Icon.symbol(.arrowLeftSquare)
    static let animationStyle = Icon.symbol(.wandAndSparkles)
    static let paneHeaders = Icon.symbol(.macwindow)
    static let fadeInactivePanes = Icon.symbol(.circleLefthalfFilled)
    static let autobalanceSplits = Icon.symbol(.equalCircle)
    static let focusFollowsPointer = Icon.symbol(.pointerArrowRays)
    static let tab = Icon.symbol(.squareOnSquare)
    static let newTab = Icon.symbol(.plusSquareOnSquare)
    static let renameTab = Icon.symbol(.pencil)
    static let closeOtherTabs = Icon.symbol(.xmarkSquare)
    static let nextTab = Icon.symbol(.arrowRightToLine)
    static let previousTab = Icon.symbol(.arrowLeftToLine)
    static let pinned = Icon.symbol(.pin)
    static let pinTab = Icon.symbol(.pin)
    static let unpinTab = Icon.symbol(.pinSlash)
    static let workspace = Icon.symbol(.rectangleStack)
    static let newWorkspace = Icon.symbol(.rectangleStackBadgePlus)
    static let moveToWorkspace = Icon.symbol(.arrowshapeTurnUpRight)
    static let workspaceTabs = Icon.symbol(.macwindowOnRectangle)
    static let sidebarToggle = Icon.symbol(.sidebarLeading)
    /// The SF Symbol name for system controls such as menus.
    var symbol: String { name }
}
