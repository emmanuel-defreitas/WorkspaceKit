//
//  BackgroundSchemeSampleScheduler.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import Foundation

/// Throttles background-scheme sampling so repeated triggers — scroll events,
/// layout passes — coalesce into at most one sample per interval.
///
/// A request made after the interval has elapsed runs immediately; one made
/// sooner replaces any pending request and runs once the interval is up.
@MainActor
final class BackgroundSchemeSampleScheduler {
    private let minimumInterval: TimeInterval
    private var lastSampleTime = Date.distantPast
    private var pendingSample: Task<Void, Never>?

    /// - Parameter minimumInterval: The minimum time between two samples.
    init(minimumInterval: TimeInterval) {
        self.minimumInterval = minimumInterval
    }

    /// Runs `sample` now, or coalesces it into one pending run when the last
    /// sample is more recent than the minimum interval.
    func request(_ sample: @escaping @MainActor () -> Void) {
        let elapsed = Date().timeIntervalSince(lastSampleTime)
        if elapsed >= minimumInterval {
            run(sample)
        } else {
            schedule(sample, after: minimumInterval - elapsed)
        }
    }

    /// Replaces any pending request with one that runs after `delay`, for
    /// triggers that need the content to settle first, such as an appearance
    /// change re-rendering the view.
    func request(after delay: TimeInterval, _ sample: @escaping @MainActor () -> Void) {
        schedule(sample, after: delay)
    }

    /// Drops the pending request, if any.
    func cancel() {
        pendingSample?.cancel()
        pendingSample = nil
    }

    private func run(_ sample: @MainActor () -> Void) {
        lastSampleTime = Date()
        sample()
    }

    private func schedule(_ sample: @escaping @MainActor () -> Void, after delay: TimeInterval) {
        pendingSample?.cancel()
        pendingSample = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.run(sample)
        }
    }
}
