//
//  SegmentedPickerThemeTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import WorkspaceUI
import SwiftUI
import Testing

/// The selected count keeps the same contrast when the window switches appearance.
struct SegmentedPickerThemeTests {
    @Test(arguments: [ColorScheme.light, .dark])
    func selectedCount(_ scheme: ColorScheme) {
        #expect(SegmentedPickerTheme.countFill(isSelected: true, scheme: scheme) == .white)
        #expect(SegmentedPickerTheme.countText(isSelected: true, scheme: scheme) == .black)
    }
}
