import AppKit
import Testing
@testable import WorkspaceKit

@MainActor
struct PaneWindowDragTests {
    private func makeWindow() -> NSWindow {
        _ = NSApplication.shared
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
            styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        return window
    }

    private func header(in window: NSWindow, overlap: CGFloat = 1) -> PaneWindowDragGuard.HeaderView {
        let frame = NSRect(x: 100, y: window.contentLayoutRect.maxY - 44 + overlap, width: 200, height: 44)
        let view = PaneWindowDragGuard.HeaderView(frame: frame)
        window.contentView!.addSubview(view)
        return view
    }

    @Test func onlyOverlappingHeadersPreventMovement() {
        let window = makeWindow()
        defer { window.close() }
        let view = header(in: window, overlap: 0)
        view.phase = .hovering
        #expect(window.isMovable)
        view.frame.origin.y += 1
        view.updateTrackingAreas()
        #expect(!window.isMovable)
        view.phase = .idle
        #expect(window.isMovable)
    }

    @Test func liftingKeepsTheOriginalDecisionUntilCancellation() {
        let window = makeWindow()
        defer { window.close() }
        window.isMovableByWindowBackground = true
        let view = header(in: window)
        view.phase = .hovering
        view.phase = .dragging
        view.frame.origin.y -= 100
        view.updateTrackingAreas()
        #expect(!window.isMovable)
        view.phase = .idle
        #expect(window.isMovable)
        #expect(window.isMovableByWindowBackground)

        // Crossing into the title bar from a lower pane must not change the window.
        view.phase = .hovering
        view.phase = .dragging
        view.frame.origin.y += 100
        view.updateTrackingAreas()
        #expect(window.isMovable)
    }

    @Test func preservesHostPolicyAndReleasesThePreviousWindow() {
        let first = makeWindow()
        let second = makeWindow()
        defer {
            first.close()
            second.close()
        }
        second.isMovable = false
        let view = header(in: first)
        view.phase = .hovering
        #expect(!first.isMovable)
        second.contentView!.addSubview(view)
        #expect(first.isMovable)
        view.phase = .idle
        #expect(!second.isMovable)
    }

    @Test func removingTheLastHoveredHeaderRestoresMovement() {
        let window = makeWindow()
        defer { window.close() }
        let first = header(in: window)
        let second = header(in: window)
        first.phase = .hovering
        second.phase = .hovering
        first.phase = .idle
        #expect(!window.isMovable)
        second.removeFromSuperview()
        #expect(window.isMovable)
    }
}
