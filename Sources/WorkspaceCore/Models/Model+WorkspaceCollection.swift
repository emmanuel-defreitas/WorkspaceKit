//
//  Model+WorkspaceCollection.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation

/// Every workspace of a window, and which one is showing.
///
/// This is the whole value Boutique saves between launches. Changing its shape, or the shape
/// of anything inside it, drops the save, and the app starts from ``starter()`` again.
///
/// Rules this type keeps:
/// - There is always at least one workspace. Closing the last one replaces it with a fresh one.
/// - ``selectedID`` always names a workspace.
/// - A new workspace is named "Workspace", numbered from 2 while another holds that name.
nonisolated public struct WorkspaceCollection: Equatable, Codable, Sendable {
    /// Workspaces available to the window in display order.
    public private(set) var workspaces: [Workspace]
    /// The workspace selected in this collection.
    public private(set) var selectedID: Workspace.ID

    /// What a first launch opens: one workspace with one tab holding one pane.
    public static func starter() -> WorkspaceCollection {
        let workspace = Workspace.starter()
        return WorkspaceCollection(workspaces: [workspace], selectedID: workspace.id)
    }

    // MARK: - Queries

    /// The workspace that's showing.
    public var selected: Workspace {
        // The rules above mean the fallback is never reached.
        workspaces.first { $0.id == selectedID } ?? workspaces[0]
    }

    /// Looks up a workspace’s position by its persistent identity.
    public func index(of workspaceID: Workspace.ID) -> Int? {
        workspaces.firstIndex { $0.id == workspaceID }
    }

    /// The workspaces a tab of the selected one could move to.
    public var otherWorkspaces: [Workspace] {
        workspaces.filter { $0.id != selectedID }
    }

    // MARK: - Changing workspaces

    /// Changes one workspace in place. Does nothing when it's gone.
    public mutating func update(_ workspaceID: Workspace.ID, _ change: (inout Workspace) -> Void) {
        guard let index = index(of: workspaceID) else { return }
        change(&workspaces[index])
    }

    /// Changes the workspace that's showing.
    public mutating func updateSelected(_ change: (inout Workspace) -> Void) {
        update(selectedID, change)
    }

    // MARK: - Opening and closing

    /// Opens a workspace after the others and selects it. Returns its ID.
    @discardableResult
    public mutating func add() -> Workspace.ID {
        let workspace = Workspace.starter(name: nextName())
        workspaces.append(workspace)
        selectedID = workspace.id
        return workspace.id
    }

    /// Changes selection only if the workspace belongs to this collection.
    public mutating func select(_ workspaceID: Workspace.ID) {
        guard index(of: workspaceID) != nil else { return }
        selectedID = workspaceID
    }

    /// Closes a workspace and its tabs. The selection moves to the one that takes its place,
    /// or the one before it. Closing the last workspace leaves a fresh one.
    public mutating func close(_ workspaceID: Workspace.ID) {
        guard let index = index(of: workspaceID) else { return }
        workspaces.remove(at: index)
        guard !workspaces.isEmpty else {
            add()
            return
        }
        if selectedID == workspaceID {
            selectedID = workspaces[min(index, workspaces.count - 1)].id
        }
    }

    // MARK: - Moving tabs

    /// Moves a tab to the end of another workspace, which stays in the background.
    public mutating func moveTab(_ tabID: WorkspaceTab.ID, from source: Workspace.ID, to destination: Workspace.ID) {
        guard source != destination,
              let sourceIndex = index(of: source),
              let destinationIndex = index(of: destination),
              let tab = workspaces[sourceIndex].takeTab(tabID)
        else { return }
        workspaces[destinationIndex].receiveTab(tab)
    }

    /// Moves a tab to a workspace of its own, and shows it.
    public mutating func moveTabToNewWorkspace(_ tabID: WorkspaceTab.ID, from source: Workspace.ID) {
        guard let sourceIndex = index(of: source),
              let tab = workspaces[sourceIndex].takeTab(tabID)
        else { return }
        let destination = add()
        update(destination) { workspace in
            // The new workspace opens with a tab of its own, which the moved tab replaces.
            let placeholder = workspace.selectedTabID
            workspace.receiveTab(tab)
            workspace.closeTab(placeholder)
        }
    }

    // MARK: - Installing

    /// Adds a workspace with this identity when it isn't here yet, seeds it, and
    /// selects it. Named workspaces (`@Workspace`) call this during setup.
    @discardableResult
    public mutating func install(
        id workspaceID: Workspace.ID,
        name: String,
        seed: (inout Workspace) -> Void = { _ in }
    ) -> Bool {
        guard index(of: workspaceID) == nil else { return false }
        var workspace = Workspace.named(id: workspaceID, name: name)
        seed(&workspace)
        workspaces.append(workspace)
        selectedID = workspaceID
        return true
    }

    /// A workspace the collection hasn't met before, for a host that builds one by hand.
    public mutating func receive(_ workspace: Workspace) {
        guard index(of: workspace.id) == nil else { return }
        workspaces.append(workspace)
        selectedID = workspace.id
    }

    // MARK: - Naming

    /// "Workspace", then "Workspace 2", "Workspace 3" and so on: the first not in use.
    private func nextName() -> String {
        let taken = Set(workspaces.map(\.name))
        guard taken.contains("Workspace") else { return "Workspace" }
        var number = 2
        while taken.contains("Workspace \(number)") { number += 1 }
        return "Workspace \(number)"
    }
}
