//
//  EnvironmentKey+backgroundScheme.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//

import SwiftUI

private struct ScrollDetectionZoneKey: EnvironmentKey {
    static let defaultValue: ClosedRange<CGFloat> = 0...60
}

// 1. Environment Key (available anywhere via @Environment(\.dynamicBackgroundScheme))
public extension EnvironmentValues {
    @Entry var backgroundScheme: ColorScheme = .light
    var scrollDetectionZone: ClosedRange<CGFloat> {
        get { self[ScrollDetectionZoneKey.self] }
        set { self[ScrollDetectionZoneKey.self] = newValue }
    }
}



// 2. Preference to bubble up the active scheme from scrolled items
public struct DynamicBackgroundSchemePreferenceKey: PreferenceKey {
    public static let defaultValue: ColorScheme? = nil

    public static func reduce(value: inout ColorScheme?, nextValue: () -> ColorScheme?) {
            // Take the most recent intersecting item
        if let next = nextValue() {
            value = next
        }
    }

    private struct ScrollDetectionZoneKey: EnvironmentKey {
        static let defaultValue: ClosedRange<CGFloat> = 0...60
    }
}

