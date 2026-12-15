//
//  ActionSoundTheme.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// The material the cues are made of. Every theme has the same cues at the same levels, so
/// changing it changes the character of the app's sounds and nothing else.
public enum ActionSoundTheme: String, CaseIterable, Hashable, Sendable, Codable {
    /// Glass, wood, air and soft mallets.
    case `default`
    /// Dry machined parts.
    case mech
    /// Knocks, drips, corks and gulps. Playful, for single moments more than all-day use.
    case bubble
    /// A click over a deep note that rings, and a lighter click letting go.
    case press
}
