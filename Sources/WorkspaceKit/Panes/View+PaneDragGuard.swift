import AppKit
import SwiftUI

public extension View {
    /// By default, hovering a movable pane's title temporarily disables window dragging
    /// when the header overlaps the title bar. Pass false if the host handles this itself.
    func paneDragPreventsWindowMovement(_ enabled: Bool) -> some View {
        environment(\.paneDragPreventsWindowMovement, enabled)
    }
}

extension EnvironmentValues {
    @Entry var paneDragPreventsWindowMovement = true
}

/// SwiftUI owns the title gesture. This background only measures the header in its
/// own window, including when a host embeds PanesView without a WorkspaceView.
struct PaneWindowDragGuard: NSViewRepresentable {
    enum Phase { case idle, hovering, dragging }
    let phase: Phase

    func makeNSView(context: Context) -> HeaderView { HeaderView() }

    func updateNSView(_ view: HeaderView, context: Context) {
        view.phase = phase
    }

    static func dismantleNSView(_ view: HeaderView, coordinator: ()) {
        view.phase = .idle
    }

    final class HeaderView: NSView {
        // Hover callbacks can arrive out of order as the pointer crosses headers.
        // Only track windows whose movement we disabled ourselves.
        private static let owners = NSMapTable<NSWindow, NSHashTable<HeaderView>>.weakToStrongObjects()
        private var ownsSuppression = false

        var phase: Phase = .idle {
            didSet { updateMovement() }
        }

        override func viewWillMove(toWindow newWindow: NSWindow?) {
            if newWindow !== window { releaseMovement() }
            super.viewWillMove(toWindow: newWindow)
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            updateMovement()
        }

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            updateMovement()
        }

        private func updateMovement() {
            guard let window else { return }
            // A lifted pane moves away from its original frame. Keep the decision
            // made on hover until the gesture ends, even outside the title bar.
            if phase == .dragging { return }
            guard phase == .hovering, overlapsTitleBar(of: window) else {
                releaseMovement()
                return
            }
            guard !ownsSuppression else { return }
            if let owners = Self.owners.object(forKey: window) {
                owners.add(self)
            } else {
                guard window.isMovable else { return }
                let owners = NSHashTable<HeaderView>.weakObjects()
                owners.add(self)
                Self.owners.setObject(owners, forKey: window)
                window.isMovable = false
            }
            ownsSuppression = true
        }

        private func overlapsTitleBar(of window: NSWindow) -> Bool {
            let top = window.contentLayoutRect.maxY
            let titleBar = NSRect(x: 0, y: top, width: window.frame.width, height: window.frame.height - top)
            return convert(bounds, to: nil).intersects(titleBar)
        }

        private func releaseMovement() {
            guard ownsSuppression, let window, let owners = Self.owners.object(forKey: window) else { return }
            ownsSuppression = false
            owners.remove(self)
            if owners.count == 0 {
                Self.owners.removeObject(forKey: window)
                window.isMovable = true
            }
        }
    }
}
