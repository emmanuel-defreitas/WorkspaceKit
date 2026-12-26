//
//  ActionSoundPlayer.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

/// Plays ``ActionSound``s, keeping each file loaded after its first use.
///
/// - ``play(_:)`` returns at once: the sound is loaded and started away from the main
///   thread (`ActionSoundVoices`), so a press never waits for the audio output.
/// - ``preload(_:)`` loads sounds ahead of their first use.
/// - A sound without a playable file is skipped, and logged once.
/// - Playing a sound again while it's still sounding restarts it.
@MainActor
public final class ActionSoundPlayer {

    /// The player ``ActionSound/play()`` uses.
    public static let shared = ActionSoundPlayer()

    /// Turns every sound off, for a "Play interface sounds" setting.
    public var isEnabled = true

    /// How loud sounds play, from 0 to 1.
    public var volume: Float = 1

    /// The theme cues play in, unless a cue pins its own.
    public var theme = ActionSoundTheme.default

    private let voices = ActionSoundVoices()

    /// Creates a player with independent volume, theme and enablement settings.
    public init() {}

    /// Schedules the cue using the current theme and volume if playback is enabled.
    public func play(_ sound: ActionSound) {
        guard isEnabled else { return }
        voices.play(sound, in: theme, volume: volume)
    }

    /// Loads sounds in the player's theme, so their first play starts sooner.
    ///
    /// - Parameter sounds: The sounds to load. Every cue, when none are named.
    public func preload(_ sounds: [ActionSound] = ActionSound.cues) {
        voices.load(sounds, in: theme)
    }
}
