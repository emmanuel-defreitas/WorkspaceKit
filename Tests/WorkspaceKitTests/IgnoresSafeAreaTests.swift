//
//  IgnoresSafeAreaTests.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import SwiftUI
import Testing
@testable import WorkspaceKit

/// The `\.ignoresSafeArea` environment key: default, set by the wrapper, and that the
/// wrapper also applies the layout behavior.
@MainActor
@Suite struct IgnoresSafeAreaTests {

    @Test func theDefaultIsFalse() async {
        let host = IgnoresSafeAreaReader()
        let _ = NSHostingController(rootView: host.view)
        await polluntil { host.reads == false }
    }

    @Test func readingThroughAncestorWrapperIsTrue() async {
        let host = IgnoresSafeAreaReader()
        let _ = NSHostingController(
            rootView: Color.clear.ignoringSafeAreaForPanes().overlay(host.view)
        )
        await polluntil { host.reads == true }
    }

    @Test func plainIgnoreSafeAreaDoesNotSetTheKey() async {
        // Only the wrapper sets the key; a bare `.ignoreSafeArea()` stays false so hosts
        // can opt in explicitly.
        let host = IgnoresSafeAreaReader()
        let _ = NSHostingController(
            rootView: Color.clear.ignoresSafeArea().overlay(host.view)
        )
        await polluntil { host.reads == false }
    }

    /// Waits briefly for the hosting controller's async body build to run.
    private func polluntil(_ condition: () -> Bool) async {
        for _ in 0 ..< 50 {
            if condition() { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }
}

/// Host view that records what the environment carries when it appears.
@MainActor
@Observable
private final class IgnoresSafeAreaReader {
    var reads: Bool?

    @ViewBuilder
    var view: some View {
        Inner(reader: self)
    }

    private struct Inner: View {
        let reader: IgnoresSafeAreaReader

        @Environment(\.ignoresSafeArea) private var ignoresSafeArea

        var body: some View {
            Color.clear
                .task { reader.reads = ignoresSafeArea }
        }
    }
}
