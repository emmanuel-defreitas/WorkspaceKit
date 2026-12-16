//
//  WorkspaceMacroTests.swift
//  WorkspaceKitMacros
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

#if canImport(WorkspaceKitMacros)
import WorkspaceKitMacros

/// What `@Workspace` expands to.
final class WorkspaceMacroTests: XCTestCase {
    private let macros: [String: any Macro.Type] = ["Workspace": WorkspaceMacro.self]

    func testEmitsAStableIdentityTitleAndInstall() {
        assertMacroExpansion(
            """
            @Workspace(title: "File Explorer")
            struct FileExplorer { }
            """,
            expandedSource: #"""
struct FileExplorer { }

/// This workspace's stable identity.
nonisolated static let workspaceID = Workspace.ID(uuidString: "0000000000007000a26ffd3857e38d24")!

/// What this workspace is called, until the host renames it.
static let title = "File Explorer"

/// A line under the title, when the attribute gave one.
static let workspaceDescription: String? = nil

/// The kinds this workspace allows, `@Paneable` views named in `panes:`.
static let allowedPaneKinds: [PaneKind] = [
    
]

/// Adds this workspace to the collection when it isn't there yet, and
/// seeds it with one tab.
static func install(in collection: inout WorkspaceCollection) {
    collection.install(id: workspaceID, name: title) {
        $0.addTab(isUntouched: false)
    }
}
"""#,
            macros: macros
        )
    }

    func testTakesTheTypeSAccessLevel() {
        assertMacroExpansion(
            """
            @Workspace(title: "Reading Room")
            public struct ReadingRoom { }
            """,
            expandedSource: #"""
public struct ReadingRoom { }

/// This workspace's stable identity.
public nonisolated static let workspaceID = Workspace.ID(uuidString: "0000000000007000aa9a554ebd89bebc")!

/// What this workspace is called, until the host renames it.
public static let title = "Reading Room"

/// A line under the title, when the attribute gave one.
public static let workspaceDescription: String? = nil

/// The kinds this workspace allows, `@Paneable` views named in `panes:`.
public static let allowedPaneKinds: [PaneKind] = [
    
]

/// Adds this workspace to the collection when it isn't there yet, and
/// seeds it with one tab.
public static func install(in collection: inout WorkspaceCollection) {
    collection.install(id: workspaceID, name: title) {
        $0.addTab(isUntouched: false)
    }
}
"""#,
            macros: macros
        )
    }

    func testRefusesANonType() {
        assertMacroExpansion(
            """
            @Workspace(title: "X")
            func workspaceFactory() { }
            """,
            expandedSource: #"""
func workspaceFactory() { }
"""#,
            diagnostics: [
                DiagnosticSpec(message: "@Workspace goes on a type, so it can name a stable workspace", line: 1, column: 1),
            ],
            macros: macros
        )
    }
}
#endif
