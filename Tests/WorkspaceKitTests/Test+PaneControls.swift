import AppKit
import SwiftUI
import Testing
@testable import WorkspaceKit

@MainActor
struct PaneControlsTests {
    /// Renders two side-by-side panes, each drawing whatever controls its content handed up,
    /// and returns the red component at the middle of each.
    private func render(_ panes: some View) throws -> (leading: CGFloat?, trailing: CGFloat?) {
        let image = try #require(ImageRenderer(content: panes.frame(width: 16, height: 8)).cgImage)
        let bitmap = NSBitmapImageRep(cgImage: image)
        return (
            bitmap.colorAt(x: 4, y: 4)?.usingColorSpace(.sRGB)?.redComponent,
            bitmap.colorAt(x: 12, y: 4)?.usingColorSpace(.sRGB)?.redComponent
        )
    }

    @Test func controlsReachTheHeaderAndStayLocalToThePane() throws {
        let panes = HStack(spacing: 0) {
            Color.black
                .paneControls { Color.white }
                .overlayPreferenceValue(PaneControlsKey.self) { $0.view }
            Color.black
                .overlayPreferenceValue(PaneControlsKey.self) { $0.view }
        }
        let pixels = try render(panes)
        #expect(pixels.leading == 1)
        #expect(pixels.trailing == 0)
    }

    @Test func outermostControlsWin() throws {
        let panes = HStack(spacing: 0) {
            Color.black
                .paneControls { Color.black }
                .paneControls { Color.white }
                .overlayPreferenceValue(PaneControlsKey.self) { $0.view }
            Color.black
        }
        #expect(try render(panes).leading == 1)
    }
}
