//
//  ToggleActionMacroDiagnosticsTests.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

@testable import ActionKitMacros
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

/// What `@ToggleAction` refuses and warns about while compiling.
final class ToggleActionMacroDiagnosticsTests: XCTestCase {
    private let macros: [String: any Macro.Type] = ["ToggleAction": ToggleActionMacro.self]

    func testRefusesAPropertyThatIsNotABool() {
        assertMacroExpansion(
            """
            struct Preferences {
                @ToggleAction(label: "Width")
                var width: Double = 240
            }
            """,
            expandedSource: """
            struct Preferences {
                var width: Double = 240
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@ToggleAction needs a Bool property; write ': Bool' or start it from true or false",
                    line: 3,
                    column: 9
                ),
            ],
            macros: macros
        )
    }

    func testRefusesAPropertyOutsideAType() {
        assertMacroExpansion(
            """
            @ToggleAction(label: "Sidebar")
            var showSidebar = false
            """,
            expandedSource: """
            var showSidebar = false
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@ToggleAction needs a property declared in a type, to put its constant beside it",
                    line: 1,
                    column: 1
                ),
            ],
            macros: macros
        )
    }

    func testRefusesAShortcutWithTwoKeys() {
        assertMacroExpansion(
            """
            struct Preferences {
                @ToggleAction(label: "Sidebar", shortcut: [.key(.cmd), .key(.k), .key(.w)])
                var showSidebar = false
            }
            """,
            expandedSource: """
            struct Preferences {
                var showSidebar = false

                /// What `showSidebar` is called, drawn with and triggered by.
                nonisolated static let showSidebarAction = ActionKit.ToggleActionDescriptor(
                    id: "showSidebar",
                    label: "Sidebar",
                    shortcut: [.key(.cmd), .key(.k), .key(.w)]
                )
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "a shortcut takes one key besides its modifiers, but this one has .k, .w",
                    line: 2,
                    column: 47
                ),
            ],
            macros: macros
        )
    }

    func testAcceptsAMultiPressAndWarnsAboutModifiersAlone() {
        assertMacroExpansion(
            """
            struct Preferences {
                @ToggleAction(label: "Search", shortcut: [.key(.shift), .key(.shift), .key(.k), .key(.w)])
                var showSearch = false
                @ToggleAction(label: "Sidebar", shortcut: [.key(.cmd), .key(.shift)])
                var showSidebar = false
            }
            """,
            expandedSource: """
            struct Preferences {
                var showSearch = false

                /// What `showSearch` is called, drawn with and triggered by.
                nonisolated static let showSearchAction = ActionKit.ToggleActionDescriptor(
                    id: "showSearch",
                    label: "Search",
                    shortcut: [.key(.shift), .key(.shift), .key(.k), .key(.w)]
                )
                var showSidebar = false

                /// What `showSidebar` is called, drawn with and triggered by.
                nonisolated static let showSidebarAction = ActionKit.ToggleActionDescriptor(
                    id: "showSidebar",
                    label: "Sidebar",
                    shortcut: [.key(.cmd), .key(.shift)]
                )
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "this shortcut has modifier keys only, so nothing triggers it; add a key, or repeat one for a multi-press shortcut",
                    line: 4,
                    column: 47,
                    severity: .warning
                ),
            ],
            macros: macros
        )
    }

    func testWarnsAboutASymbolTheSystemDoesNotHave() throws {
        try XCTSkipIf(SymbolCheck.systemNames == nil, "This system's symbol list can't be read")

        assertMacroExpansion(
            """
            struct Preferences {
                @ToggleAction(label: "Sidebar", icon: [.symbol("sidebar.leading"), .symbol("not.a.symbol")])
                var showSidebar = false
            }
            """,
            expandedSource: """
            struct Preferences {
                var showSidebar = false

                /// What `showSidebar` is called, drawn with and triggered by.
                nonisolated static let showSidebarAction = ActionKit.ToggleActionDescriptor(
                    id: "showSidebar",
                    label: "Sidebar",
                    icon: [.symbol("sidebar.leading"), .symbol("not.a.symbol")]
                )
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'not.a.symbol' isn't an SF Symbol on this Mac, so no icon will be drawn for it",
                    line: 2,
                    column: 80,
                    severity: .warning
                ),
            ],
            macros: macros
        )
    }
}
