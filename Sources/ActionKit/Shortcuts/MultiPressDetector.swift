//
//  MultiPressDetector.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation

/// Counts presses of one key and says when enough of them came quickly enough to make a
/// multi-press.
///
/// - A press later than ``interval`` after the one before starts the count again.
/// - The count starts again once it fires, so three quick presses fire a double-press once.
public struct MultiPressDetector: Sendable {
    /// The longest pause between two presses of a multi-press, in seconds. It's the pause
    /// macOS allows a double-click by default.
    public static let defaultInterval: TimeInterval = 0.5

    /// How many presses fire the detector.
    public let count: Int
    /// The longest gap in seconds between consecutive presses.
    public let interval: TimeInterval

    private var presses = 0
    private var lastPress: TimeInterval?

    /// Counts consecutive presses within the specified interval.
    public init(count: Int, interval: TimeInterval = MultiPressDetector.defaultInterval) {
        self.count = max(count, 1)
        self.interval = interval
    }

    /// Records a press and returns whether it completes the multi-press.
    ///
    /// - Parameter time: When the key went down, in seconds on any steady clock.
    public mutating func press(at time: TimeInterval) -> Bool {
        if let lastPress, time - lastPress > interval { presses = 0 }
        presses += 1
        lastPress = time

        guard presses >= count else { return false }
        reset()
        return true
    }

    /// Forgets the presses so far, for when another key breaks the run.
    public mutating func reset() {
        presses = 0
        lastPress = nil
    }
}
