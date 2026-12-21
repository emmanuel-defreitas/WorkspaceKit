//
//  WorkspaceKitMacrosPlugin.swift
//  WorkspaceKitMacros
//
//  Created by Emmanuel De Freitas on 12/16/26.
//

import SwiftCompilerPlugin
import SwiftSyntaxMacros

/// The compiler plugin's entry point: the macros WorkspaceKit provides.
@main
struct WorkspaceKitMacrosPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        PaneableMacro.self,
        WorkspaceMacro.self,
    ]
}
