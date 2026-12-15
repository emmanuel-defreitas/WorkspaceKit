//
//  Extension+Icon.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import CorporaUI
import SFSymbols

/// Workspace icon names; host applications register the Jiggicons artwork.
nonisolated public extension Icon {
    static let add = Icon.jiggicon("add", menu: .plus)
    static let close = Icon.jiggicon("dismiss", menu: .xmark)
    static let collapse = Icon.jiggicon("chevron-down", menu: .chevronDown)
    static let expand = Icon.jiggicon("chevron-right", menu: .chevronRight)
    static let tree = Icon.jiggicon("list-bar-tree", menu: .listBulletRectangle)
    static let pane = Icon.jiggicon("slide-text-title", menu: .rectangle)
    static let paneDrag = Icon.jiggicon("drag", menu: .line3Horizontal)
    static let splitLeft = Icon.jiggicon("panel-left", menu: .insetFilledLefthalfRectangle)
    static let splitRight = Icon.jiggicon("panel-right", menu: .insetFilledRighthalfRectangle)
    static let splitUp = Icon.jiggicon("panel-top", menu: .insetFilledTophalfRectangle)
    static let splitDown = Icon.jiggicon("panel-bottom", menu: .insetFilledBottomhalfRectangle)
    static let splitColumns = Icon.jiggicon("layout-column-two", menu: .rectangleSplit2x1)
    static let splitRows = Icon.jiggicon("layout-row-two", menu: .rectangleSplit1x2)
    static let focusLeft = Icon.jiggicon("arrow-left", menu: .arrowLeft)
    static let focusRight = Icon.jiggicon("arrow-right", menu: .arrowRight)
    static let focusUp = Icon.jiggicon("arrow-up", menu: .arrowUp)
    static let focusDown = Icon.jiggicon("arrow-down", menu: .arrowDown)
    static let zoomPane = Icon.jiggicon("arrow-maximize", menu: .arrowUpLeftAndArrowDownRight)
    static let restoreLayout = Icon.jiggicon("arrow-minimize", menu: .arrowDownRightAndArrowUpLeft)
    static let balancePanes = Icon.jiggicon("layout-column-three", menu: .rectangleSplit3x1)
    static let moveToNewTab = Icon.jiggicon("arrow-square-up-right", menu: .arrowUpRightSquare)
    static let nextPane = Icon.jiggicon("arrow-square-right", menu: .arrowRightSquare)
    static let previousPane = Icon.jiggicon("arrow-square-left", menu: .arrowLeftSquare)
    static let animationStyle = Icon.jiggicon("wand", menu: .wandAndSparkles)
    static let paneHeaders = Icon.jiggicon("window-header-horizontal", menu: .macwindow)
    static let fadeInactivePanes = Icon.jiggicon("circle-half-fill", menu: .circleLefthalfFilled)
    static let autobalanceSplits = Icon.jiggicon("equal-circle", menu: .equalCircle)
    static let focusFollowsPointer = Icon.jiggicon("cursor-hover", menu: .pointerArrowRays)
    static let tab = Icon.jiggicon("tab-desktop", menu: .squareOnSquare)
    static let newTab = Icon.jiggicon("tab-add", menu: .plusSquareOnSquare)
    static let renameTab = Icon.jiggicon("rename", menu: .pencil)
    static let closeOtherTabs = Icon.jiggicon("dismiss-square-multiple", menu: .xmarkSquare)
    static let nextTab = Icon.jiggicon("arrow-next", menu: .arrowRightToLine)
    static let previousTab = Icon.jiggicon("arrow-previous", menu: .arrowLeftToLine)
    static let pinned = Icon.jiggicon("pin", menu: .pin)
    static let pinTab = Icon.jiggicon("tab-pin", menu: .pin)
    static let unpinTab = Icon.jiggicon("pin-off", menu: .pinSlash)
    static let workspace = Icon.jiggicon("stack", menu: .rectangleStack)
    static let newWorkspace = Icon.jiggicon("stack-add", menu: .rectangleStackBadgePlus)
    static let moveToWorkspace = Icon.jiggicon("stack-arrow-forward", menu: .arrowshapeTurnUpRight)
    static let workspaceTabs = Icon.jiggicon("tab-desktop-multiple", menu: .macwindowOnRectangle)
    var symbol: String { symbolName ?? "square.dashed" }
}
