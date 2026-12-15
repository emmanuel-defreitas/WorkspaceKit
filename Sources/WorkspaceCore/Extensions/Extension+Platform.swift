//
//  Extension+Platform.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Platform values used by workspace styling.
extension Color {
    static var systemWindowBackground: Color {
#if os(macOS)
        Color(nsColor: .windowBackgroundColor)
#else
        Color(uiColor: .systemBackground)
#endif
    }
    static var systemControlBackground: Color {
#if os(macOS)
        Color(nsColor: .controlBackgroundColor)
#else
        Color(uiColor: .secondarySystemBackground)
#endif
    }
}

/// Reduce Motion for controller-driven transitions.
extension Animation {
    static var isReduced: Bool {
#if os(macOS)
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
#else
        UIAccessibility.isReduceMotionEnabled
#endif
    }
}
