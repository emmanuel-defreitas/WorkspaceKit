import AppKit
import SwiftUI
import Testing
@testable import WorkspaceKit

@MainActor
struct PaneTitleTests {
    @Test func titleOverrideStaysLocalToThePane() throws {
        let panes = HStack(spacing: 0) {
            Color.black.paneTitle("Earthrise")
                .overlayPreferenceValue(PaneTitleKey.self) { value in
                    if value?.title == "Earthrise" { Color.white }
                }
            Color.black
                .overlayPreferenceValue(PaneTitleKey.self) { value in
                    if value != nil { Color.white }
                }
        }
        .frame(width: 16, height: 8)
        let image = try #require(ImageRenderer(content: panes).cgImage)
        let bitmap = NSBitmapImageRep(cgImage: image)
        #expect(bitmap.colorAt(x: 4, y: 4)?.usingColorSpace(.sRGB)?.redComponent == 1)
        #expect(bitmap.colorAt(x: 12, y: 4)?.usingColorSpace(.sRGB)?.redComponent == 0)
    }
}
