//
//  DynamicBackgroundScheme+Preference.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import SwiftUI

/// Bubbles the sampled background scheme up to ancestors that sit outside a
/// sampling container — such as a pane header — which cannot read the
/// `\.dynamicBackgroundScheme` environment injected inside it.
///
/// `nil` means no container below has sampled yet.
public struct DynamicBackgroundSchemePreferenceKey: PreferenceKey {
    public static let defaultValue: ColorScheme? = nil

    public static func reduce(value: inout ColorScheme?, nextValue: () -> ColorScheme?) {
        if let next = nextValue() { value = next }
    }
}
