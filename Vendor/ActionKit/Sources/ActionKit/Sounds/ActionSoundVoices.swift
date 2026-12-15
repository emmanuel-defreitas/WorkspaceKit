//
//  ActionSoundVoices.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import AVFAudio
import OSLog

/// The loaded sounds of an ``ActionSoundPlayer``, loaded and played on a queue of their own.
///
/// Starting a sound can block for as long as the audio output takes to wake, which was
/// measured at close to half a second for the first sound after launch. On the main thread
/// that holds up the press that asked for the sound, so nothing here runs there.
///
/// - Everything it holds is only touched on ``queue``, which is what makes it safe to hand
///   between threads.
/// - Sounds start in the order they were asked for.
final class ActionSoundVoices: @unchecked Sendable {

    private let queue = DispatchQueue(label: "ActionKit.Sounds", qos: .userInteractive)

    private var players: [URL: AVAudioPlayer] = [:]

    /// The sounds already reported missing, each with the theme it was asked for in, so
    /// each one is logged once.
    private var missing: Set<[String]> = []

    private let logger = Logger(subsystem: "ActionKit", category: "Sounds")

    /// Starts a sound from its beginning.
    ///
    /// - Parameter theme: The theme a cue plays in when it has none pinned.
    func play(_ sound: ActionSound, in theme: ActionSoundTheme, volume: Float) {
        queue.async { [self] in
            guard let player = player(for: sound, in: theme) else { return }
            player.volume = volume
            player.currentTime = 0
            player.play()
        }
    }

    /// Loads sounds without playing them.
    func load(_ sounds: [ActionSound], in theme: ActionSoundTheme) {
        queue.async { [self] in
            for sound in sounds { _ = player(for: sound, in: theme) }
        }
    }

    /// Returns once every sound asked for so far has been loaded and started.
    func waitUntilIdle() {
        queue.sync {}
    }

    /// The loaded player for a sound, or `nil` when its file is missing or unreadable.
    private func player(for sound: ActionSound, in theme: ActionSoundTheme) -> AVAudioPlayer? {
        let key = [sound.fileName, sound.fileExtension, (sound.theme ?? theme).rawValue]
        guard !missing.contains(key) else { return nil }
        guard let url = sound.url(in: theme) else { return reportMissing(key) }
        if let player = players[url] { return player }

        guard let player = try? AVAudioPlayer(contentsOf: url) else { return reportMissing(key) }
        player.prepareToPlay()
        players[url] = player
        return player
    }

    private func reportMissing(_ key: [String]) -> AVAudioPlayer? {
        missing.insert(key)
        logger.warning("No playable file for the sound \(key.joined(separator: " "))")
        return nil
    }
}
