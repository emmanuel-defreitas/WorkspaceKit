//
//  PaneableMacroTests.swift
//  WorkspaceKitMacros
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

#if canImport(WorkspaceKitMacros)
import WorkspaceKitMacros

/// What `@Paneable` expands to.
final class PaneableMacroTests: XCTestCase {
    private let macros: [String: any Macro.Type] = ["Paneable": PaneableMacro.self]

    func testEmitsAKindAndItsRegistration() {
        assertMacroExpansion(
            """
            @Paneable
            struct FileExplorer: View {
                var body: some View { Text("Explorer") }
            }
            """,
            expandedSource: #"""
struct FileExplorer: View {
    var body: some View { Text("Explorer") }
}

/// The pane kind that shows `FileExplorer`.
nonisolated static let paneKind = PaneKind(rawValue: "file_explorer")

/// Registers `FileExplorer` with the host's `PaneKindRegistry`.
static func register(in registry: PaneKindRegistry, constrain workspaceID: Workspace.ID? = nil) {
    registry.register(Self.paneKind, constrain: workspaceID) { context in
        FileExplorer().environment(\.paneContext, context)
    }
}
"""#,
            macros: macros
        )
    }

    func testTakesTheStructsAccessLevel() {
        assertMacroExpansion(
            """
            @Paneable
            public struct Notes: View {
                var body: some View { Text("Notes") }
            }
            """,
            expandedSource: #"""
public struct Notes: View {
    var body: some View { Text("Notes") }
}

/// The pane kind that shows `Notes`.
public nonisolated static let paneKind = PaneKind(rawValue: "notes")

/// Registers `Notes` with the host's `PaneKindRegistry`.
public static func register(in registry: PaneKindRegistry, constrain workspaceID: Workspace.ID? = nil) {
    registry.register(Self.paneKind, constrain: workspaceID) { context in
        Notes().environment(\.paneContext, context)
    }
}
"""#,
            macros: macros
        )
    }

    func testRefusesATypeWithoutABody() {
        assertMacroExpansion(
            """
            @Paneable
            struct NotAView { }
            """,
            expandedSource: #"""
struct NotAView { }
"""#,
            diagnostics: [
                DiagnosticSpec(message: "@Paneable goes on a View struct, so it can be opened as a pane", line: 1, column: 1),
            ],
            macros: macros
        )
    }
}
#endif
