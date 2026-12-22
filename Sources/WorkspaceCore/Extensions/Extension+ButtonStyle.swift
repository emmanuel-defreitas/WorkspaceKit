//
//  Extension+ButtonStyle.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/19/26.
//

import SwiftUI

    // MARK: - AnyButtonStyle

    /// A type-erased button style, for choosing between different styles at runtime.
public struct AnyButtonStyle: PrimitiveButtonStyle {
    private let makeStyledButton: @MainActor (Configuration) -> AnyView

        /// Wraps built-in styles such as `.bordered` and `.borderedProminent`.
   public  init(_ style: some PrimitiveButtonStyle) {
        makeStyledButton = { configuration in
            AnyView(Button(configuration).buttonStyle(style))
        }
    }

        /// Wraps your own `ButtonStyle` types.
    public init(custom style: some ButtonStyle) {
        makeStyledButton = { configuration in
            AnyView(Button(configuration).buttonStyle(style))
        }
    }

    public func makeBody(configuration: Configuration) -> some View {
        makeStyledButton(configuration)
    }
}

    // MARK: - Shorthand

extension PrimitiveButtonStyle where Self == AnyButtonStyle {
    /// Wraps a primitive style so different branches can return the same type.
    public static func any(_ style: some PrimitiveButtonStyle) -> Self {
        Self(style)
    }

   /// Adapts a button style while preserving the button’s trigger behavior.
   public static func any(custom style: some ButtonStyle) -> Self {
        Self(custom: style)
    }
}
