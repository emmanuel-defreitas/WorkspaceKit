//
//  ActionSoundPlayerTests.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import Foundation
import Testing
@testable import ActionKit

/// Playing a sound without holding up whoever asked for it.
@Suite struct ActionSoundPlayerTests {

    /// Starting the first sound wakes the audio output, which can take half a second. The
    /// press that asked for it must not wait that long.
    @Test @MainActor func playingReturnsBeforeTheSoundStarts() {
        let player = ActionSoundPlayer()
        player.volume = 0

        let clock = ContinuousClock()
        let elapsed = clock.measure {
            for cue in ActionSound.cues { player.play(cue) }
        }

        #expect(elapsed < .milliseconds(50))
    }

    @Test func aSoundWithoutAFileIsSkipped() {
        let voices = ActionSoundVoices()
        voices.play(ActionSound(fileName: "missing"), in: .default, volume: 0)
        voices.load([ActionSound(fileName: "missing")], in: .mech)
        voices.waitUntilIdle()
    }
}
