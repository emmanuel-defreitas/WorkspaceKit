//
//  ActionSound.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation

/// A short interface sound.
///
/// - The static members are the cues of [cuelume](https://cuelume.dev), one for each job in
///   an interface: `.tap`, `.toggle`, `.success` and so on. Their audio ships with ActionKit
///   in every ``ActionSoundTheme``, and they play in the player's theme unless
///   ``themed(_:)`` pins one.
/// - ``init(fileName:fileExtension:)`` names a sound of your own, looked up in the app's
///   main bundle.
public struct ActionSound: Hashable, Sendable {
    /// The cue's name, or the file's name without its extension for a sound of your own.
    public let fileName: String
    /// The filename suffix used to look up the recording in its bundle.
    public let fileExtension: String
    /// Whether the sound is a cuelume cue, which ActionKit has in every theme.
    public let isCue: Bool
    /// The theme a cue always plays in. `nil` follows the player's theme.
    public let theme: ActionSoundTheme?

    /// A sound of your own, from a file in the app's main bundle.
    public init(fileName: String, fileExtension: String = "wav") {
        self.init(fileName: fileName, fileExtension: fileExtension, isCue: false, theme: nil)
    }

    private init(fileName: String, fileExtension: String, isCue: Bool, theme: ActionSoundTheme?) {
        self.fileName = fileName
        self.fileExtension = fileExtension
        self.isCue = isCue
        self.theme = theme
    }

    /// A cuelume cue, by its name.
    public static func cue(_ name: String) -> ActionSound {
        ActionSound(fileName: name, fileExtension: "wav", isCue: true, theme: nil)
    }

    /// The cue pinned to one theme, whatever the player's is. A sound of your own has no
    /// themes and is returned as it is.
    public func themed(_ theme: ActionSoundTheme) -> ActionSound {
        guard isCue else { return self }
        return ActionSound(fileName: fileName, fileExtension: fileExtension, isCue: true, theme: theme)
    }

    // MARK: - Queries

    /// Where the sound's file is, or `nil` when there isn't one.
    ///
    /// - Parameter theme: The theme a cue plays in when it has none pinned.
    public func url(in theme: ActionSoundTheme = .default) -> URL? {
        guard isCue else {
            return Bundle.main.url(forResource: fileName, withExtension: fileExtension)
        }
        let name = "\((self.theme ?? theme).rawValue)-\(fileName)"
        return Bundle.module.url(forResource: name, withExtension: fileExtension)
    }
}
