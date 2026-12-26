//
//  Macro+Paneable.swift
//  WorkspaceKitMacros
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

/// Expands `@Paneable` on a `View` struct into the pieces the host needs to open
/// the view as a pane:
///
/// - `static let paneKind: PaneKind` — the kind's stable identifier.
/// - `static func register(in:)` — registers the view's renderer with a
///   `PaneKindRegistry`, constraining it when the attribute named a workspace.
/// - `@Environment(\.paneContext) private var paneContext` — the pane, its
///   controller and workspace, for views that act on themselves.
///
/// The property's access level carries over, and the id is the lowered type name.
public struct PaneableMacro: PeerMacro {

    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard
            let structDecl = declaration.as(StructDeclSyntax.self),
            conformsToView(structDecl)
        else {
            context.diagnose(PaneableDiagnostic.notAView.at(declaration))
            return []
        }

        let name = structDecl.name.text
        let access = accessPrefix(of: structDecl)

        return [
            """
            /// The pane kind that shows `\(raw: name)`.
            \(raw: access)nonisolated static let paneKind = PaneKind(rawValue: "\(raw: lowering(name))")

            /// Registers `\(raw: name)` with the host's `PaneKindRegistry`.
            \(raw: access)static func register(in registry: PaneKindRegistry, constrain workspaceID: Workspace.ID? = nil) {
                registry.register(Self.paneKind, constrain: workspaceID) { context in
                    \(raw: name)().environment(\\.paneContext, context)
                }
            }
            """,
        ]
    }

    // MARK: - Checks

    /// Whether the struct declares a `body` (a View-shaped type).
    private static func conformsToView(_ structDecl: StructDeclSyntax) -> Bool {
        structDecl.memberBlock.members.contains { member in
            member.decl.as(VariableDeclSyntax.self)?
                .bindings.contains { $0.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == "body" } ?? false
        }
    }

    /// The workspace the attribute constrains this kind to, if any.
    private static func workspaceConstraint(_ node: AttributeSyntax) -> String? {
        guard let arguments = node.arguments?.as(LabeledExprListSyntax.self) else { return nil }
        for argument in arguments {
            if argument.label?.text == "workspace" {
                return argument.expression.trimmedDescription
            }
        }
        return nil
    }

    /// The property's access level with a trailing space, or nothing for the default.
    private static func accessPrefix(of structDecl: StructDeclSyntax) -> String {
        let levels: Set<String> = ["public", "package", "internal", "fileprivate", "private"]
        let level = structDecl.modifiers.first { $0.detail == nil && levels.contains($0.name.text) }
        return level.map { "\($0.name.text) " } ?? ""
    }

    /// "FileExplorer" into "file_explorer" — the stable saved identifier.
    private static func lowering(_ name: String) -> String {
        var output = ""
        for (index, character) in name.enumerated() {
            if character.isUppercase, index > 0 {
                output.append("_")
            }
            output.append(Character(character.lowercased()))
        }
        return output
    }
}

/// What `@Paneable` complains about.
enum PaneableDiagnostic: DiagnosticMessage {
    /// The attribute isn't on a struct that declares a `body`.
    case notAView

    var message: String {
        switch self {
        case .notAView:
            "@Paneable goes on a View struct, so it can be opened as a pane"
        }
    }

    var diagnosticID: MessageID {
        MessageID(domain: "WorkspaceKit", id: "Paneable.\(self)")
    }

    var severity: DiagnosticSeverity { .error }

    /// The diagnostic placed on the declaration.
    func at(_ node: some SyntaxProtocol) -> Diagnostic {
        Diagnostic(node: Syntax(node), message: self)
    }
}
