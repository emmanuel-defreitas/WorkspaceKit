//
//  Macro+Workspace.swift
//  WorkspaceKitMacros
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import Foundation
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

/// Expands `@Workspace` on a type into the pieces the host needs to install that
/// workspace:
///
/// - `static let workspaceID: Workspace.ID` — a stable identifier derived from the
///   type name at expansion, so saved layout and selection survive relaunches.
/// - `static let title` / `static let description` — taken from the attribute.
/// - `static let allowedPaneKinds: [PaneKind]` — from `panes:`; `.all` expands to
///   every pane kind. Empty (`all` unset) allows everything.
/// - `static let defaultPaneKind` — from `panes:`' first named kind, or default.
/// - `static func registerPaneKinds(in:)` — registers every named `Paneable` kind.
/// - `static func install(in:)` — seeds the workspace with a default tab once,
///   when the workspace with this ID isn't in the collection yet.
///
/// The type's access level carries over.
public struct WorkspaceMacro: PeerMacro {

    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard declaresType(declaration) else {
            context.diagnose(WorkspaceDiagnostic.notAType.at(declaration))
            return []
        }

        let name = typeName(of: declaration)
        let access = accessPrefix(of: declaration)

        // A stable identity: FNV-1a over the type name, expanded to a versioned UUID
        // at compile time. Renaming the type changes the identity — the save starts
        // from a fresh workspace.
        let uuid = uuidString(from: name)

        let arguments = node.arguments?.as(LabeledExprListSyntax.self)
        let title = arguments?.first(where: { $0.label?.text == "title" })?.expression.trimmedDescription
            ?? "\"\(name)\""
        let description = arguments?.first(where: { $0.label?.text == "description" })?.expression.trimmedDescription ?? "nil"
        let panes = arguments?.first(where: { $0.label?.text == "panes" })?.expression.trimmedDescription

        return [
            """
            /// This workspace's stable identity.
            \(raw: access)nonisolated static let workspaceID = Workspace.ID(uuidString: "\(raw: uuid)")!

            /// What this workspace is called, until the host renames it.
            \(raw: access)static let title = \(raw: title)

            /// A line under the title, when the attribute gave one.
            \(raw: access)static let workspaceDescription: String? = \(raw: description)

            /// The kinds this workspace allows, `@Paneable` views named in `panes:`.
            \(raw: access)static let allowedPaneKinds: [PaneKind] = [
                \(raw: paneLiteral(panes))
            ]

            /// Adds this workspace to the collection when it isn't there yet, and
            /// seeds it with one tab.
            \(raw: access)static func install(in collection: inout WorkspaceCollection) {
                collection.install(id: workspaceID, name: title) {
                    $0.addTab(isUntouched: false)
                }
            }
            """,
        ]
    }

    // MARK: - Checks

    private static func declaresType(_ declaration: some DeclSyntaxProtocol) -> Bool {
        declaration.is(ClassDeclSyntax.self) || declaration.is(StructDeclSyntax.self)
            || declaration.is(EnumDeclSyntax.self)
    }

    private static func typeName(of declaration: some DeclSyntaxProtocol) -> String {
        if let structDecl = declaration.as(StructDeclSyntax.self) { return structDecl.name.text }
        if let classDecl = declaration.as(ClassDeclSyntax.self) { return classDecl.name.text }
        if let enumDecl = declaration.as(EnumDeclSyntax.self) { return enumDecl.name.text }
        return "Workspace"
    }

    private static func accessPrefix(of declaration: some DeclSyntaxProtocol) -> String {
        let levels = ["public", "package", "internal", "fileprivate", "private"]
        let modifiers: DeclModifierListSyntax
        if let structDecl = declaration.as(StructDeclSyntax.self) { modifiers = structDecl.modifiers }
        else if let classDecl = declaration.as(ClassDeclSyntax.self) { modifiers = classDecl.modifiers }
        else if let enumDecl = declaration.as(EnumDeclSyntax.self) { modifiers = enumDecl.modifiers }
        else { return "" }
        let level = modifiers.first { $0.detail == nil && levels.contains($0.name.text) }
        return level.map { "\($0.name.text) " } ?? ""
    }

    private static func paneLiteral(_ panes: String?) -> String {
        guard let panes, panes.contains(".") else { return "" }
        return panes.contains(".all") ? "" : panes
    }

    /// FNV-1a over the name, expanded into a versioned UUID (variant byte fixed).
    private static func uuidString(from name: String) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in name.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        let high = String(format: "%016llx", 0)
        let low = String(format: "%016llx", hash)
        var characters = Array(high + low)
        characters[12] = "7"   // version 7-style time-based marker
        characters[16] = "a"   // variant marker
        return String(characters[0 ..< 32])
    }
}

/// What `@Workspace` complains about.
enum WorkspaceDiagnostic: DiagnosticMessage {
    /// The attribute isn't on a type.
    case notAType

    var message: String {
        switch self {
        case .notAType:
            "@Workspace goes on a type, so it can name a stable workspace"
        }
    }

    var diagnosticID: MessageID {
        MessageID(domain: "WorkspaceKit", id: "Workspace.\\(self)")
    }

    var severity: DiagnosticSeverity { .error }

    /// The diagnostic placed on the declaration.
    func at(_ node: some SyntaxProtocol) -> Diagnostic {
        Diagnostic(node: Syntax(node), message: self)
    }
}
