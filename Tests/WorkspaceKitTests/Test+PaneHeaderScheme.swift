import AppKit
import SwiftUI
import Testing
import WorkspaceCore
@testable import WorkspaceKit

/// A header takes its scheme from the content behind it, in either app appearance.
@MainActor
@Suite(.serialized)
struct PaneHeaderSchemeTests {
    nonisolated static let appearances = [NSAppearance.Name.aqua, .darkAqua]

    @Test(arguments: appearances)
    func contentDecidesWhateverTheAppearance(_ appearance: NSAppearance.Name) async throws {
        #expect(try await Fixture(Color.black, appearance).scheme(expecting: .dark) == .dark)
        #expect(try await Fixture(Color.white, appearance).scheme(expecting: .light) == .light)
    }

    /// Clear content shows the pane's own surface, which does follow the appearance.
    @Test func clearContentFollowsTheAppearance() async throws {
        #expect(try await Fixture(Color.clear, .aqua).scheme(expecting: .light) == .light)
        #expect(try await Fixture(Color.clear, .darkAqua).scheme(expecting: .dark) == .dark)
    }

    @Test(arguments: appearances)
    func scrollingFromDarkToLightAndBackSwitchesTheHeader(_ appearance: NSAppearance.Name) async throws {
        let fixture = Fixture(ScrollView {
            VStack(spacing: 0) {
                Color.black.frame(height: 200)
                Color.white.frame(height: 600)
            }
        }, appearance)
        #expect(try await fixture.scheme(expecting: .dark) == .dark)
        try fixture.scroll(to: 300)
        #expect(try await fixture.scheme(expecting: .light) == .light)
        try fixture.scroll(to: 0)
        #expect(try await fixture.scheme(expecting: .dark) == .dark)
    }

    /// The blur is excluded from the reading, so a dark header can't keep itself dark.
    @Test func theHeaderIsNotPartOfWhatItReads() async throws {
        let fixture = Fixture(Color.white, .aqua, startingAs: .dark)
        #expect(try await fixture.scheme(expecting: .light) == .light)
    }

    /// Hosts content under a header's blur, the way a pane does.
    private final class Fixture {
        private final class Reading { var latest: ColorScheme? }
        private let reading = Reading()
        private let window: NSWindow

        init(_ content: some View, _ appearance: NSAppearance.Name, startingAs scheme: ColorScheme = .light) {
            let reading = reading
            window = NSWindow(
                contentRect: CGRect(x: 0, y: 0, width: 240, height: 200),
                styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: appearance)
            window.contentView = NSHostingView(rootView: PaneFixture(scheme: scheme, content: content) {
                reading.latest = $0
            })
            window.orderBack(nil)
        }

        /// The scheme once it's the expected one, or whatever it still is after five seconds.
        func scheme(expecting expected: ColorScheme) async throws -> ColorScheme? {
            let deadline = ContinuousClock.now + .seconds(5)
            while reading.latest != expected, ContinuousClock.now < deadline {
                try await Task.sleep(for: .milliseconds(50))
            }
            // Long enough for another reading, which has to agree.
            try await Task.sleep(for: .milliseconds(400))
            return reading.latest
        }

        func scroll(to offset: CGFloat) throws {
            func scrollView(in view: NSView) -> NSScrollView? {
                (view as? NSScrollView) ?? view.subviews.lazy.compactMap(scrollView).first
            }
            let scroll = try #require(window.contentView.flatMap(scrollView))
            scroll.contentView.scroll(to: CGPoint(x: 0, y: offset))
            scroll.reflectScrolledClipView(scroll.contentView)
        }

        isolated deinit { window.close() }
    }
}

/// The parts of a pane the reading depends on: its surface, with the header laid over it.
private struct PaneFixture<Content: View>: View {
    let scheme: ColorScheme
    let content: Content
    let onChange: (ColorScheme) -> Void
    @Namespace private var namespace

    var body: some View {
        PaneSurfaceView(isFocused: false, namespace: namespace) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background { PaneHeaderSchemeReader(bandHeight: PaneTheme.headerHeight, onChange: onChange) }
        }
        .overlay(alignment: .top) {
            PaneHeaderBackdrop(scheme: scheme).frame(height: PaneTheme.headerBackdropHeight)
        }
        .frame(width: 240, height: 200)
    }
}
