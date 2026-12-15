//
//  SymbolCheck.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation
import SwiftSyntax
import SwiftSyntaxMacros

/// Checks the symbol names in an `icon:` argument against the SF Symbols the Mac doing the
/// build has, and warns about the ones it doesn't know.
///
/// It's a warning and not an error: a newer system can have symbols this one lacks. When the
/// system's list can't be read, nothing is checked.
enum SymbolCheck {

    /// The system's list of symbol names, with the year each one was added.
    private static let listPath =
        "/System/Library/CoreServices/CoreGlyphs.bundle/Contents/Resources/name_availability.plist"

    /// Every symbol name the system has, or `nil` when its list can't be read.
    static let systemNames: Set<String>? = {
        guard
            let data = FileManager.default.contents(atPath: listPath),
            let list = try? PropertyListSerialization.propertyList(from: data, format: nil),
            let symbols = (list as? [String: Any])?["symbols"] as? [String: Any]
        else { return nil }
        return Set(symbols.keys)
    }()

    static func diagnose(_ expression: ExprSyntax, in context: some MacroExpansionContext) {
        guard let systemNames else { return }
        for literal in symbolNames(in: expression) {
            guard let name = literal.representedLiteralValue, !systemNames.contains(name) else {
                continue
            }
            context.diagnose(ActionDiagnostic.unknownSymbol(name).at(literal))
        }
    }

    /// The name literals of `.symbol("name")` and of each one in an array of them.
    private static func symbolNames(in expression: ExprSyntax) -> [StringLiteralExprSyntax] {
        let calls = expression.as(ArrayExprSyntax.self)?.elements.map(\.expression) ?? [expression]
        return calls.compactMap { call in
            guard
                let call = call.as(FunctionCallExprSyntax.self),
                call.calledExpression.as(MemberAccessExprSyntax.self)?.declName.baseName.text == "symbol"
            else { return nil }
            return call.arguments.first?.expression.as(StringLiteralExprSyntax.self)
        }
    }
}
