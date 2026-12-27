//
//  DynamicBackgroundSchemePreferenceKeyTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import SwiftUI
import Testing
import WorkspaceUI

/// A later sampled scheme wins; an unsampled sibling leaves the value alone.
struct DynamicBackgroundSchemePreferenceKeyTests {
    @Test func defaultIsUnsampled() {
        #expect(DynamicBackgroundSchemePreferenceKey.defaultValue == nil)
    }

    @Test func sampledSchemeReplacesTheValue() {
        var value: ColorScheme? = .light
        DynamicBackgroundSchemePreferenceKey.reduce(value: &value) { .dark }
        #expect(value == .dark)
    }

    @Test func unsampledSiblingKeepsTheValue() {
        var value: ColorScheme? = .dark
        DynamicBackgroundSchemePreferenceKey.reduce(value: &value) { nil }
        #expect(value == .dark)
    }
}
