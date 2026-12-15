//
//  ActionSound+Cues.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// The fourteen cuelume cues. Pick one by the job it does, not by how it sounds.
extension ActionSound {

    // MARK: - Input

    /// Buttons, links and anything activated directly.
    public static let tap = cue("tap")
    /// Text entry.
    public static let type = cue("type")
    /// Picking from a dropdown, a menu or a list.
    public static let select = cue("select")
    /// Switching between two states.
    public static let toggle = cue("toggle")

    // MARK: - Motion

    /// A menu, drawer, dialog or disclosure opening.
    public static let open = cue("open")
    /// Closing or dismissing.
    public static let close = cue("close")
    /// Moving between pages, tabs or items of a gallery.
    public static let navigate = cue("navigate")

    // MARK: - Outcomes

    /// Something finished and was confirmed.
    public static let success = cue("success")
    /// Something finished, but needs a look.
    public static let warning = cue("warning")
    /// A failure or a refusal the user can recover from.
    public static let error = cue("error")

    // MARK: - Presence

    /// Slow work starting.
    public static let loading = cue("loading")
    /// A result is there, with nothing to confirm.
    public static let ready = cue("ready")
    /// The app is blocked until the user answers.
    public static let attention = cue("attention")
    /// A number animating to a new value.
    public static let count = cue("count")

    // MARK: - Queries

    /// Every cue, in the order above.
    public static let cues: [ActionSound] = [
        tap, type, select, toggle, open, close, navigate,
        success, warning, error, loading, ready, attention, count,
    ]
}
