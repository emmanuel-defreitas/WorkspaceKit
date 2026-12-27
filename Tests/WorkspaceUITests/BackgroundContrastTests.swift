import SwiftUI
import Testing
@testable import WorkspaceUI

/// The rule behind every adaptive header: the content decides, and text always reads.
struct BackgroundContrastTests {
    /// Every gray, plus saturated colors, must get the text color that contrasts most.
    @Test func everyBackgroundGetsTheTextThatContrastsMost() {
        for red in stride(from: 0.0, through: 1, by: 0.1) {
            for green in stride(from: 0.0, through: 1, by: 0.1) {
                for blue in stride(from: 0.0, through: 1, by: 0.1) {
                    let luminance = BackgroundContrast.relativeLuminance(red: red, green: green, blue: blue)
                    let text: Double = BackgroundContrast.scheme(over: luminance) == .dark ? 1 : 0
                    // 4.5 is the WCAG AA minimum for body text.
                    #expect(BackgroundContrast.ratio(text, luminance) >= 4.5)
                    #expect(BackgroundContrast.ratio(text, luminance)
                            >= BackgroundContrast.ratio(1 - text, luminance) - 0.05)
                }
            }
        }
    }

    @Test func knownRatiosMatchTheStandard() {
        #expect(abs(BackgroundContrast.ratio(1, 0) - 21) < 0.001)
        #expect(BackgroundContrast.ratio(0.4, 0.4) == 1)
        #expect(abs(BackgroundContrast.relativeLuminance(red: 1, green: 1, blue: 1) - 1) < 0.001)
    }

    /// Scrolling from dark to light and back switches once each way, not at the same point.
    @Test func aSchemeHoldsUntilTheBackgroundClearlyChanges() {
        let nearThreshold = BackgroundContrast.crossover + 0.02
        #expect(BackgroundContrast.scheme(over: nearThreshold, keeping: .dark) == .dark)
        #expect(BackgroundContrast.scheme(over: nearThreshold, keeping: .light) == .light)
        #expect(BackgroundContrast.scheme(over: nearThreshold) == .light)
        #expect(BackgroundContrast.scheme(over: 0.9, keeping: .dark) == .light)
        #expect(BackgroundContrast.scheme(over: 0.02, keeping: .light) == .dark)
    }
}
