//
//  Store+Workspace+Controller.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import Boutique
import SwiftUI

/// Coordinates tabs, panes and focus using the host's observable collection.
/// - Reads the authoritative collection on demand without copying it into a second store.
/// - Applies synchronous writes inside the preference-selected animation transaction.
/// - The UserDefaults initializer adapts Boutique and preserves the saved collection key.
/// - Intent methods keep layout and selection valid through the workspace value models.
@Observable
public final class WorkspaceController {

    /// The saved workspaces. It has no setter: change it through ``update(_:_:)`` or
    /// ``updateCollection(_:_:)``.
    @ObservationIgnored private let readCollection: () -> WorkspaceCollection
    @ObservationIgnored private let writeCollection: (WorkspaceCollection) -> Void

    /// The current value supplied by the window’s collection store.
    public var collection: WorkspaceCollection { readCollection() }

    /// Uses a host-owned observable store directly, retaining Observation tracking. Writes happen synchronously in the layout transaction.
    public init(
        preferences: WorkspacePreferences,
        read: @escaping () -> WorkspaceCollection,
        write: @escaping (WorkspaceCollection) -> Void
    ) {
        self.preferences = preferences
        self.readCollection = read
        self.writeCollection = write
    }

    /// The preferences shared by controller actions and the view hierarchy.
    public let preferences: WorkspacePreferences

    /// The host's named pane kinds. `nil` until a host registers one; intent methods
    /// fall back to the workspace's default kind.
    public weak var paneKindRegistry: PaneKindRegistry?

    /// The area the selected tab's panes are tiled in, reported by `PanesView`. It isn't
    /// saved: it only decides whether another pane fits, for ``canSplit(_:toward:)``.
    public var panesSize: CGSize = .zero

    /// Convenience initializer with the default preferences, for a plugin-and-play workspace.
    ///
    /// Uses a default `WorkspacePreferences(storage: .standard)`, so its controls save to
    /// the real defaults domain. Pass a suite when the host needs previews or tests isolated.
    /// - Parameters:
    ///   - storage: Where the workspaces are saved. Previews and tests pass their own suite,
    ///     so they don't touch the real one.
    public convenience init(storage: UserDefaults = .standard) {
        self.init(preferences: WorkspacePreferences(storage: storage), storage: storage)
    }

    /// Connects the supplied preferences to a Boutique-backed collection in the given defaults suite.
    ///
    /// - Parameters:
    ///   - preferences: Decides how changes animate and whether panes autobalance.
    ///   - storage: Where the workspaces are saved. Previews and tests pass their own suite,
    ///     so they don't touch the real one.
    public convenience init(preferences: WorkspacePreferences, storage: UserDefaults = .standard) {
        let store = WorkspacePersistence(storage: storage)
        self.init(preferences: preferences,
            read: { store.collection }, write: { store.$collection.set($0) }
        )
    }

    // MARK: - Reading

    /// The workspace that's showing.
    public var workspace: Workspace { collection.selected }

    /// All workspaces available to this controller.
    public var workspaces: [Workspace] { collection.workspaces }

    /// The current workspace’s tabs in display order.
    public var tabs: [WorkspaceTab] { workspace.tabs }

    /// The tabs kept in the stacked badge at the start of the tab bar.
    public var pinnedTabs: [WorkspaceTab] { workspace.pinnedTabs }

    /// True while one more tab can be pinned (``Workspace/maxPinnedTabs``).
    public var canPinTab: Bool { workspace.canPinTab }

    /// True when pinning or unpinning a tab would do something: unpinning always does,
    /// pinning only while there is room.
    public func canTogglePinned(_ tab: WorkspaceTab) -> Bool { tab.isPinned || canPinTab }

    /// The tabs of the tab bar.
    public var unpinnedTabs: [WorkspaceTab] { workspace.unpinnedTabs }

    /// The active tab used for pane intents and layout.
    public var selectedTab: WorkspaceTab? { workspace.selectedTab }

    // MARK: - Writing

    /// How a change to the workspace animates.
    public enum Motion {
        /// The pane motion chosen in the preferences.
        case layout
        /// A change of focus, which fades panes without moving them.
        case focus
        /// At once. Used for changes the view has already drawn, such as a dragged divider.
        case none
    }

    /// Applies a change to a copy of the workspace that's showing and saves it, animated.
    public func update(_ motion: Motion = .layout, _ change: (inout Workspace) -> Void) {
        updateCollection(motion) { $0.updateSelected(change) }
    }

    /// Applies a change to a copy of all the workspaces and saves it, animated.
    ///
    /// A change that leaves them as they were is dropped, so nothing is saved and no view is
    /// told to update.
    public func updateCollection(_ motion: Motion = .layout, _ change: (inout WorkspaceCollection) -> Void) {
        var changed = collection
        change(&changed)
        guard changed != collection else { return }

        let animation: Animation? = switch motion {
        case .layout, .focus: preferences.animation
        case .none: nil
        }
        if let animation {
            withAnimation(animation) { writeCollection(changed) }
        } else {
            writeCollection(changed)
        }
    }
}
