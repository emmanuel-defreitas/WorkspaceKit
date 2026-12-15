//
//  ShortcutCheck.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftSyntax
import SwiftSyntaxMacros

/// Checks a `shortcut:` argument while compiling, when it's written as `.key(...)` literals.
///
/// It follows the rules `ActionShortcut` resolves by at run time:
/// - A key written more than once makes a multi-press shortcut, which is always valid; the
///   other keys are ignored.
/// - Otherwise, more than one key besides the modifiers is an error.
/// - Otherwise, modifiers alone get a warning, since nothing would trigger them.
///
/// Anything it can't read as literals is left for the compiler and the run time.
enum ShortcutCheck {

    /// The case names of `ActionKey` that are modifiers.
    static let modifiers: Set<String> = ["cmd", "shift", "option", "control", "capsLock"]

    static func diagnose(_ expression: ExprSyntax, in context: some MacroExpansionContext) {
        guard let keys = keys(in: expression), !keys.isEmpty else { return }

        let isMultiPress = Set(keys).count < keys.count
        guard !isMultiPress else { return }

        let others = keys.filter { !modifiers.contains($0) }
        if others.count > 1 {
            context.diagnose(ActionDiagnostic.severalKeys(others).at(expression))
        } else if others.isEmpty {
            context.diagnose(ActionDiagnostic.modifiersOnly.at(expression))
        }
    }

    /// The key names in `.key(.w)` or `[.key(.cmd), .key(.w)]`, or `nil` when any part of
    /// the expression is written another way.
    private static func keys(in expression: ExprSyntax) -> [String]? {
        if let array = expression.as(ArrayExprSyntax.self) {
            var names: [String] = []
            for element in array.elements {
                guard let name = key(in: element.expression) else { return nil }
                names.append(name)
            }
            return names
        }
        return key(in: expression).map { [$0] }
    }

    /// The key name in a single `.key(.w)`.
    private static func key(in expression: ExprSyntax) -> String? {
        guard
            let call = expression.as(FunctionCallExprSyntax.self),
            call.calledExpression.as(MemberAccessExprSyntax.self)?.declName.baseName.text == "key",
            call.arguments.count == 1,
            let key = call.arguments.first?.expression.as(MemberAccessExprSyntax.self)
        else { return nil }
        return key.declName.baseName.text
    }
}
