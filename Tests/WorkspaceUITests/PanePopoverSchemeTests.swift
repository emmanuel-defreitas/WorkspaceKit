#if os(macOS)
import AppKit
import SwiftUI
import Testing
@testable import WorkspaceUI

/// The popover opens on the app's glass, so it can't take the scheme of the header it opens from.
@MainActor
struct PanePopoverSchemeTests {
    /// How bright the popover is on white, which drops as its labels turn dark.
    private func brightness(header: ColorScheme, app: ColorScheme?) async throws -> Double {
        let size = CGSize(width: 160, height: 80)
        let popover = PanePopover(splits: [], onSplit: { _ in }, onZoom: {})
            .environment(\.canZoom, true)
            .environment(\.popoverColorScheme, app)
            .environment(\.colorScheme, header)
            .frame(width: size.width, height: size.height)
        let host = NSHostingView(rootView: popover)
        host.frame = CGRect(origin: .zero, size: size)
        host.appearance = NSAppearance(named: .aqua)
        host.layoutSubtreeIfNeeded()
        return try #require(await RegionLuminanceSampler().relativeLuminance(of: host.bounds, in: host))
    }

    @Test func theAppsSchemeWinsOverTheHeaders() async throws {
        let light = try await brightness(header: .light, app: nil)
        #expect(try await brightness(header: .dark, app: nil) > light)
        #expect(try await brightness(header: .dark, app: .light) == light)
    }
}
#endif
