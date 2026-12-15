//
//  ActionKitPlugin.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftCompilerPlugin
import SwiftSyntaxMacros

/// The compiler plugin's entry point: the list of macros ActionKit provides.
@main
struct ActionKitPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        ToggleActionMacro.self,
    ]
}
