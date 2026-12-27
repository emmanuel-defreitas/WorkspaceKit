#if os(macOS)
import AppKit
import SwiftUI
import Testing
@testable import WorkspaceUI

/// Reads the sampler against views whose colors are known.
@MainActor
struct RegionLuminanceReadingTests {
    private func luminance(_ content: some View, _ appearance: NSAppearance.Name) async throws -> Double {
        let host = NSHostingView(rootView: content.frame(width: 80, height: 40))
        host.frame = CGRect(x: 0, y: 0, width: 80, height: 40)
        host.appearance = NSAppearance(named: appearance)
        host.layoutSubtreeIfNeeded()
        let region = CGRect(x: 0, y: 0, width: 80, height: 20)
        return try #require(await RegionLuminanceSampler().relativeLuminance(of: region, in: host))
    }

    /// Text on a clear background sits on the document's color, not on black.
    @Test func clearContentReadsAsTheDocumentBehindIt() async throws {
        #expect(try await luminance(Color.clear, .aqua) > 0.8)
        #expect(try await luminance(Color.clear, .darkAqua) < 0.1)
    }

    @Test func opaqueContentReadsTheSameInBothAppearances() async throws {
        for appearance in [NSAppearance.Name.aqua, .darkAqua] {
            #expect(try await luminance(Color.black, appearance) < 0.01)
            #expect(try await luminance(Color.white, appearance) > 0.95)
        }
    }

    /// Only the asked-for band counts: here the top is black and the rest is white.
    @Test func onlyTheRegionIsRead() async throws {
        let content = VStack(spacing: 0) { Color.black; Color.white }
        #expect(try await luminance(content, .aqua) < 0.05)
    }
}
#endif
