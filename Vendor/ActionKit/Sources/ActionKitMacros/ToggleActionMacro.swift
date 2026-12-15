//
//  ToggleActionMacro.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

/// Expands `@ToggleAction` on a `Bool` property into a constant beside it that describes
/// the action.
///
/// `showSidebar` gets `static let showSidebarAction`, a `ToggleActionDescriptor` built from
/// the attribute's arguments with the property's name as its id.
///
/// - The property must be a single `Bool` declared in a type.
/// - The constant takes the property's access level, and is `nonisolated` so it reads the
///   same from any actor.
/// - Shortcuts and symbol names written as literals are checked while compiling.
public struct ToggleActionMacro: PeerMacro {

    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard
            let variable = declaration.as(VariableDeclSyntax.self),
            variable.bindings.count == 1,
            let binding = variable.bindings.first,
            let identifier = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier
        else {
            context.diagnose(ActionDiagnostic.notAProperty.at(declaration))
            return []
        }

        // `@Observable` copies a tracked property's attributes onto the `_name` storage it
        // adds, which brings this macro along. The property itself already has its constant.
        guard !isObservationStorage(variable, named: identifier.text) else { return [] }

        guard isBool(binding) else {
            context.diagnose(ActionDiagnostic.notABool.at(binding))
            return []
        }

        guard let enclosing = context.lexicalContext.first, isType(enclosing) else {
            context.diagnose(ActionDiagnostic.notInAType.at(declaration))
            return []
        }

        let arguments = node.arguments?.as(LabeledExprListSyntax.self) ?? []
        for argument in arguments {
            switch argument.label?.text {
            case "shortcut": ShortcutCheck.diagnose(argument.expression, in: context)
            case "icon": SymbolCheck.diagnose(argument.expression, in: context)
            default: break
            }
        }

        let name = identifier.text.trimmingBackticks
        let passedOn = arguments.map { argument in
            "\(argument.label?.text ?? "_"): \(argument.expression.trimmedDescription)"
        }
        let initializer = (["id: \"\(name)\""] + passedOn).joined(separator: ",\n    ")

        return [
            """
            /// What `\(raw: name)` is called, drawn with and triggered by.
            \(raw: accessPrefix(of: variable))nonisolated static let \(raw: name)Action = ActionKit.ToggleActionDescriptor(
                \(raw: initializer)
            )
            """
        ]
    }

    // MARK: - Checks

    /// Whether the binding is written as a `Bool`, or starts from `true` or `false`.
    private static func isBool(_ binding: PatternBindingSyntax) -> Bool {
        if let type = binding.typeAnnotation?.type.trimmedDescription {
            return type == "Bool" || type == "Swift.Bool"
        }
        return binding.initializer?.value.is(BooleanLiteralExprSyntax.self) ?? false
    }

    /// Whether the property is the underscored, `@ObservationIgnored` storage that
    /// `@Observable` writes for a tracked property.
    private static func isObservationStorage(_ variable: VariableDeclSyntax, named name: String) -> Bool {
        name.hasPrefix("_") && variable.attributes.contains { attribute in
            attribute.as(AttributeSyntax.self)?.attributeName.trimmedDescription == "ObservationIgnored"
        }
    }

    /// Whether the syntax declares or extends a type, where a `static` member can live.
    private static func isType(_ syntax: Syntax) -> Bool {
        syntax.is(ClassDeclSyntax.self) || syntax.is(StructDeclSyntax.self)
            || syntax.is(EnumDeclSyntax.self) || syntax.is(ActorDeclSyntax.self)
            || syntax.is(ExtensionDeclSyntax.self)
    }

    /// The property's access level with a trailing space, or nothing for the default.
    /// A setter-only level, as in `private(set)`, is skipped.
    private static func accessPrefix(of variable: VariableDeclSyntax) -> String {
        let levels: Set<String> = ["public", "package", "internal", "fileprivate", "private"]
        let level = variable.modifiers.first { $0.detail == nil && levels.contains($0.name.text) }
        return level.map { "\($0.name.text) " } ?? ""
    }
}

private extension String {
    /// The name without the backticks that let a keyword be used as an identifier.
    var trimmingBackticks: String {
        String(filter { $0 != "`" })
    }
}
