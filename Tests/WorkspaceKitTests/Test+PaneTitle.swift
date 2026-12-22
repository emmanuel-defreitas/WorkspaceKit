import AppKit
import SwiftUI
import Testing
@testable import WorkspaceKit

@MainActor
struct PaneTitleTests {
    @Test func titleContrastsWithThePixelsBehindIt() throws {
        // A solid glyph avoids font-specific antialiasing in the sampled pixel.
        for level in [0.0, 0.25, 0.44, 0.48, 0.5, 0.75, 1.0] {
            let view = Color(white: level)
                .paneTitle()
                .overlayPreferenceValue(PaneTitleKey.self) { preference in
                    Rectangle().modifier(PaneTitleContrast(enabled: preference != nil))
                }
                .frame(width: 8, height: 8)
            let image = try #require(ImageRenderer(content: view).cgImage)
            let pixel = NSBitmapImageRep(cgImage: image).colorAt(x: 4, y: 4)
            let color = try #require(pixel?.usingColorSpace(.sRGB))
            if level < 0.46 {
                #expect(color.redComponent > 0.9, "Expected white over \(level)")
            } else {
                #expect(color.redComponent < 0.1, "Expected black over \(level)")
            }
        }
    }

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
