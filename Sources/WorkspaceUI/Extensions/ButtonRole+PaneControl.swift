//
//  ButtonRole+PaneControl.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/17/26.
//

import SwiftUI

// 1. Role definition with default system colors and SF Symbols
public enum PaneControlButtonRole {
    case none
    case close
    case minimize
    case resize

    var defaultColor: Color {
        switch self {
            case .none: return Color(nsColor: .systemGray)
            case .close: return Color(nsColor: .systemRed)
            case .minimize: return Color(nsColor: .systemYellow)
            case .resize: return Color(nsColor: .systemGreen)
        }
    }

    var defaultSymbol: String? {
        switch self {
            case .none: return nil
            case .close: return "xmark"
            case .minimize: return "minus"
            case .resize: return "plus"
        }
    }
}
