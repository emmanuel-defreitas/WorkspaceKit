//
//  ActionDiagnostic.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftDiagnostics
import SwiftSyntax

/// The errors and warnings the action macros report while compiling.
enum ActionDiagnostic: DiagnosticMessage {
    /// The attribute isn't on a single named property.
    case notAProperty
    /// The property isn't a `Bool`.
    case notABool
    /// The property isn't a member of a type, so there's nowhere for a `static` constant.
    case notInAType
    /// A shortcut that isn't a multi-press names more than one key besides its modifiers.
    case severalKeys([String])
    /// A shortcut names modifier keys alone, and none of them twice.
    case modifiersOnly
    /// A symbol name the Mac doing the build doesn't have.
    case unknownSymbol(String)

    var message: String {
        switch self {
        case .notAProperty:
            "@ToggleAction goes on a single property, such as 'var showSidebar = false'"
        case .notABool:
            "@ToggleAction needs a Bool property; write ': Bool' or start it from true or false"
        case .notInAType:
            "@ToggleAction needs a property declared in a type, to put its constant beside it"
        case .severalKeys(let keys):
            "a shortcut takes one key besides its modifiers, but this one has "
                + keys.map { ".\($0)" }.joined(separator: ", ")
        case .modifiersOnly:
            "this shortcut has modifier keys only, so nothing triggers it; add a key, or "
                + "repeat one for a multi-press shortcut"
        case .unknownSymbol(let name):
            "'\(name)' isn't an SF Symbol on this Mac, so no icon will be drawn for it"
        }
    }

    var diagnosticID: MessageID {
        let id = switch self {
        case .notAProperty: "notAProperty"
        case .notABool: "notABool"
        case .notInAType: "notInAType"
        case .severalKeys: "severalKeys"
        case .modifiersOnly: "modifiersOnly"
        case .unknownSymbol: "unknownSymbol"
        }
        return MessageID(domain: "ActionKit", id: id)
    }

    var severity: DiagnosticSeverity {
        switch self {
        case .modifiersOnly, .unknownSymbol: .warning
        default: .error
        }
    }

    /// The diagnostic placed on a piece of the source.
    func at(_ node: some SyntaxProtocol) -> Diagnostic {
        Diagnostic(node: Syntax(node), message: self)
    }
}
