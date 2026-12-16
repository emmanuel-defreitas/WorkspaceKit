//
//  ButtonSizeTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import WorkspaceUI
import Testing

/// The metrics of a ``ButtonView``'s sizes.
@MainActor @Suite struct ButtonSizeTests {

    @Test func everyMetricGrowsWithTheSize() {
        let sizes: [ButtonView.Size] = [.small, .medium, .large]
        for (smaller, larger) in zip(sizes, sizes.dropFirst()) {
            #expect(smaller.controlHeight < larger.controlHeight)
            #expect(smaller.iconSide < larger.iconSide)
            #expect(smaller.verticalSide < larger.verticalSide)
            #expect(smaller.horizontalPadding < larger.horizontalPadding)
        }
    }

    @Test func anIconFitsInsideItsControl() {
        for size in ButtonView.Size.allCases {
            #expect(size.iconSide < size.controlHeight)
            #expect(size.controlHeight <= size.verticalSide)
        }
    }
}
