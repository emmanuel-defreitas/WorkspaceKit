//
//  ActionSoundTests.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import Foundation
import Testing

/// Where a sound's file is looked up.
@Suite struct ActionSoundTests {

    @Test func namesFourteenCues() {
        #expect(ActionSound.cues.count == 14)
        #expect(Set(ActionSound.cues).count == 14)
        #expect(ActionSound.cues.filter(\.isCue).count == 14)
    }

    @Test(arguments: ActionSoundTheme.allCases)
    func shipsEveryCueInEveryTheme(theme: ActionSoundTheme) {
        for cue in ActionSound.cues {
            #expect(cue.url(in: theme) != nil, "\(theme.rawValue)-\(cue.fileName)")
        }
    }

    @Test func aPinnedThemeWinsOverThePlayers() {
        let pinned = ActionSound.ready.themed(.bubble)

        #expect(pinned.url(in: .mech) == ActionSound.ready.url(in: .bubble))
        #expect(pinned.url(in: .mech) != ActionSound.ready.url(in: .mech))
    }

    @Test func looksForASoundOfYourOwnInTheAppAndGivesItNoTheme() {
        let chime = ActionSound(fileName: "chime", fileExtension: "caf")

        #expect(chime.isCue == false)
        #expect(chime.themed(.mech) == chime)
        #expect(chime.url() == nil)
    }
}
