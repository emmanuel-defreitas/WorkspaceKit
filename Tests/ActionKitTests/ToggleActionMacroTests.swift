//
//  ToggleActionMacroTests.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKitMacros
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

/// What `@ToggleAction` expands to.
final class ToggleActionMacroTests: XCTestCase {
    private let macros: [String: any Macro.Type] = ["ToggleAction": ToggleActionMacro.self]

    func testWritesAConstantBesideTheProperty() {
        assertMacroExpansion(
            """
            class ViewModel {
                @ToggleAction(
                    /// What the action is called.
                    label: "Toggle Sidebar",
                    icon: [.symbol("sidebar.leading"), .symbol("sidebar.left", value: true)],
                    sound: .tap,
                    shortcut: [.key(.cmd), .key(.shift), .key(.w)]
                )
                let showSidebar: Bool = false
            }
            """,
            expandedSource: """
            class ViewModel {
                let showSidebar: Bool = false

                /// What `showSidebar` is called, drawn with and triggered by.
                nonisolated static let showSidebarAction = ActionKit.ToggleActionDescriptor(
                    id: "showSidebar",
                    label: "Toggle Sidebar",
                    icon: [.symbol("sidebar.leading"), .symbol("sidebar.left", value: true)],
                    sound: .tap,
                    shortcut: [.key(.cmd), .key(.shift), .key(.w)]
                )
            }
            """,
            macros: macros
        )
    }

    func testTakesThePropertysAccessLevelAndAnInferredBool() {
        assertMacroExpansion(
            """
            public struct Preferences {
                @ToggleAction(label: "Inspector")
                public private(set) var showInspector = true
            }
            """,
            expandedSource: """
            public struct Preferences {
                public private(set) var showInspector = true

                /// What `showInspector` is called, drawn with and triggered by.
                public nonisolated static let showInspectorAction = ActionKit.ToggleActionDescriptor(
                    id: "showInspector",
                    label: "Inspector"
                )
            }
            """,
            macros: macros
        )
    }
}
