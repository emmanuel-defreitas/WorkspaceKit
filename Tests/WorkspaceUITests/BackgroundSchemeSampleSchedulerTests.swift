//
//  BackgroundSchemeSampleSchedulerTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/26/26.
//

import Foundation
import Testing
@testable import WorkspaceUI

/// The scheduler coalesces rapid requests into one pending sample.
@MainActor
struct BackgroundSchemeSampleSchedulerTests {
    @MainActor
    private final class Counter {
        var value = 0
        func increment() { value += 1 }
    }

    @Test func idleRequestRunsImmediately() {
        let scheduler = BackgroundSchemeSampleScheduler(minimumInterval: 60)
        let counter = Counter()
        scheduler.request(counter.increment)
        #expect(counter.value == 1)
    }

    @Test func rapidRequestsCoalesceIntoOnePendingRun() async throws {
        let scheduler = BackgroundSchemeSampleScheduler(minimumInterval: 0.05)
        let counter = Counter()
        scheduler.request(counter.increment)
        scheduler.request(counter.increment)
        scheduler.request(counter.increment)
        #expect(counter.value == 1)
        try await Task.sleep(for: .milliseconds(400))
        #expect(counter.value == 2)
    }

    @Test func cancelDropsThePendingRun() async throws {
        let scheduler = BackgroundSchemeSampleScheduler(minimumInterval: 0.05)
        let counter = Counter()
        scheduler.request(counter.increment)
        scheduler.request(counter.increment)
        scheduler.cancel()
        try await Task.sleep(for: .milliseconds(400))
        #expect(counter.value == 1)
    }

    @Test func delayedRequestReplacesThePendingRun() async throws {
        let scheduler = BackgroundSchemeSampleScheduler(minimumInterval: 0.05)
        let counter = Counter()
        scheduler.request(counter.increment)
        scheduler.request(counter.increment)
        scheduler.request(after: 0.1, counter.increment)
        try await Task.sleep(for: .milliseconds(400))
        #expect(counter.value == 2)
    }
}
