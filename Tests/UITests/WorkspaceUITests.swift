//
//  WorkspaceUITests.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import XCTest

/// Real pointer and keyboard events against the package's standalone host.
@MainActor
final class WorkspaceUITests: XCTestCase {
    private var app: XCUIApplication!
    private var panes: XCUIElementQuery { app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "workspace.pane.")) }
    private var dividers: XCUIElementQuery { app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "workspace.divider.")) }

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        XCTAssertTrue(panes.firstMatch.waitForExistence(timeout: 10))
    }

    override func tearDownWithError() throws { app.terminate() }

    private func split() {
        app.menuBars.menuBarItems["Panes"].click()
        app.menuItems["Split Right"].click()
        expectCount(2)
    }

    private func expectCount(_ count: Int) {
        let predicate = NSPredicate { [self] _, _ in panes.count == count }
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: predicate, object: nil)], timeout: 5), .completed, app.debugDescription)
    }

    func testSplitFocusAndZoom() {
        split()
        let first = panes.element(boundBy: 0)
        let second = panes.element(boundBy: 1)
        XCTAssertLessThan(first.frame.maxX, second.frame.maxX)
        XCTAssertEqual(second.isSelected, true)
        first.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6)).click()
        XCTAssertEqual(first.isSelected, true)
        app.typeKey(XCUIKeyboardKey.rightArrow.rawValue, modifierFlags: [.option, .command])
        XCTAssertEqual(second.isSelected, true)
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [.shift, .command])
        expectCount(1)
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [.shift, .command])
        expectCount(2)
    }

    func testDividerDragAndBalance() {
        split()
        let pane = panes.element(boundBy: 0)
        let before = pane.frame.width
        let divider = dividers.firstMatch
        let start = divider.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.click(forDuration: 0.1, thenDragTo: start.withOffset(CGVector(dx: 90, dy: 0)))
        XCTAssertGreaterThan(pane.frame.width, before + 40)
        divider.doubleClick()
        XCTAssertEqual(pane.frame.width, before, accuracy: 3)
    }

    func testHeaderDragSwapsPanes() {
        split()
        let first = panes.element(boundBy: 0)
        let second = panes.element(boundBy: 1)
        let firstID = first.identifier
        let secondID = second.identifier
        let identifier = firstID.replacingOccurrences(of: "workspace.pane.", with: "workspace.header.")
        let header = app.descendants(matching: .any)[identifier]
        header.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.5))
            .click(forDuration: 0.2, thenDragTo: second.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)))
        XCTAssertGreaterThan(app.descendants(matching: .any)[firstID].frame.minX, app.descendants(matching: .any)[secondID].frame.minX)
        XCTAssertEqual(app.descendants(matching: .any)[firstID].isSelected, true)
    }

    func testWindowActivationPreservesFocusedPane() {
        split()
        let focused = panes.element(boundBy: 1)
        let identifier = focused.identifier
        app.buttons["Open Other Window"].click()
        XCTAssertTrue(app.windows["Other Window"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["window.state"].value as? String, "inactive")
        app.windows["Workspace Tests"].click()
        XCTAssertEqual(app.staticTexts["window.state"].value as? String, "active")
        XCTAssertEqual(app.descendants(matching: .any)[identifier].isSelected, true)
        let shot = XCTAttachment(screenshot: app.windows["Workspace Tests"].screenshot())
        shot.lifetime = .keepAlways
        add(shot)
    }
}
