//
//  ActionSound+Play.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// Playing a sound without reaching for the player.
extension ActionSound {

    /// Plays the sound on the shared ``ActionSoundPlayer``.
    @MainActor
    public func play() {
        ActionSoundPlayer.shared.play(self)
    }
}
